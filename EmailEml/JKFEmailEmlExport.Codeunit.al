namespace JKF.EmailEml;

using System.Email;
using System.Text;
using System.Utilities;

/// <summary>
/// Builds an unsent .eml draft (To, Cc, Bcc, Subject, attachments, empty body)
/// from a BC email message and downloads it, so it can be opened in Outlook.
/// </summary>
codeunit 50216 "JKF Email Eml Export"
{
    InherentEntitlements = X;
    InherentPermissions = X;

    var
        NoRecipientsErr: Label 'The email has no recipients.';
        MessageNotFoundErr: Label 'The email message could not be found.';
        CRLF: Text[2];

    procedure DownloadAsEml(MessageId: Guid)
    var
        EmailMessage: Codeunit "Email Message";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        ToList: List of [Text];
        CcList: List of [Text];
        BccList: List of [Text];
        Subject: Text;
        Boundary: Text;
        FileName: Text;
    begin
        if not EmailMessage.Get(MessageId) then
            Error(MessageNotFoundErr);

        CRLF[1] := 13;
        CRLF[2] := 10;

        EmailMessage.GetRecipients(Enum::"Email Recipient Type"::"To", ToList);
        EmailMessage.GetRecipients(Enum::"Email Recipient Type"::Cc, CcList);
        EmailMessage.GetRecipients(Enum::"Email Recipient Type"::Bcc, BccList);
        if ToList.Count() + CcList.Count() + BccList.Count() = 0 then
            Error(NoRecipientsErr);

        Subject := EmailMessage.GetSubject();
        Boundary := '----=_JKF_' + DelChr(Format(CreateGuid()), '=', '{}-');

        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);

        // Headers. X-Unsent makes Outlook open the file as an editable draft.
        WriteLine(OutStr, 'X-Unsent: 1');
        WriteAddressHeader(OutStr, 'To', ToList);
        WriteAddressHeader(OutStr, 'Cc', CcList);
        WriteAddressHeader(OutStr, 'Bcc', BccList);
        WriteLine(OutStr, 'Subject: ' + EncodeHeaderValue(Subject));
        WriteLine(OutStr, 'MIME-Version: 1.0');
        WriteLine(OutStr, 'Content-Type: multipart/mixed; boundary="' + Boundary + '"');
        WriteLine(OutStr, '');

        // Empty body
        WriteLine(OutStr, '--' + Boundary);
        WriteLine(OutStr, 'Content-Type: text/plain; charset="utf-8"');
        WriteLine(OutStr, 'Content-Transfer-Encoding: 7bit');
        WriteLine(OutStr, '');
        WriteLine(OutStr, '');

        // Attachments
        if EmailMessage.Attachments_First() then
            repeat
                WriteAttachment(OutStr, EmailMessage, Boundary);
            until EmailMessage.Attachments_Next() = 0;

        WriteLine(OutStr, '--' + Boundary + '--');

        FileName := MakeFileName(Subject);
        TempBlob.CreateInStream(InStr);
        DownloadFromStream(InStr, '', '', '', FileName);
    end;

    local procedure WriteAttachment(var OutStr: OutStream; var EmailMessage: Codeunit "Email Message"; Boundary: Text)
    var
        ContentType: Text;
        Name: Text;
        EncodedName: Text;
    begin
        ContentType := EmailMessage.Attachments_GetContentType();
        if ContentType = '' then
            ContentType := 'application/octet-stream';
        Name := EmailMessage.Attachments_GetName();
        EncodedName := EncodeHeaderValue(Name);

        WriteLine(OutStr, '--' + Boundary);
        WriteLine(OutStr, 'Content-Type: ' + ContentType + '; name="' + EncodedName + '"');
        WriteLine(OutStr, 'Content-Transfer-Encoding: base64');
        WriteLine(OutStr, 'Content-Disposition: attachment; filename="' + EncodedName + '"');
        WriteLine(OutStr, '');
        WriteBase64Wrapped(OutStr, EmailMessage.Attachments_GetContentBase64());
        WriteLine(OutStr, '');
    end;

    local procedure WriteBase64Wrapped(var OutStr: OutStream; Base64: Text)
    var
        Pos: Integer;
        Len: Integer;
    begin
        Len := StrLen(Base64);
        Pos := 1;
        while Pos <= Len do begin
            WriteLine(OutStr, CopyStr(Base64, Pos, 76));
            Pos += 76;
        end;
    end;

    local procedure WriteAddressHeader(var OutStr: OutStream; HeaderName: Text; Addresses: List of [Text])
    var
        Address: Text;
        Value: Text;
    begin
        if Addresses.Count() = 0 then
            exit;
        foreach Address in Addresses do begin
            if Value <> '' then
                Value += ', ';
            Value += Address;
        end;
        WriteLine(OutStr, HeaderName + ': ' + Value);
    end;

    /// <summary>RFC 2047 encoding so æ/ø/å etc. survive in headers.</summary>
    local procedure EncodeHeaderValue(Value: Text): Text
    var
        Base64Convert: Codeunit "Base64 Convert";
        i: Integer;
    begin
        for i := 1 to StrLen(Value) do
            if (Value[i] > 126) or (Value[i] < 32) or (Value[i] = '"') then
                exit('=?utf-8?B?' + Base64Convert.ToBase64(Value, TextEncoding::UTF8) + '?=');
        exit(Value);
    end;

    local procedure MakeFileName(Subject: Text): Text
    var
        FileName: Text;
    begin
        FileName := DelChr(Subject, '=', '\/:*?"<>|[]');
        FileName := DelChr(FileName, '<>', ' ');
        if FileName = '' then
            FileName := 'Email';
        exit(CopyStr(FileName, 1, 100) + '.eml');
    end;

    local procedure WriteLine(var OutStr: OutStream; Line: Text)
    begin
        OutStr.WriteText(Line + CRLF);
    end;
}
