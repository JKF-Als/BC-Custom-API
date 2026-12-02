namespace JKF.EmailEml;

using System.Email;

pageextension 50215 "JKF Email Editor Eml" extends "Email Editor"
{
    actions
    {
        addafter(ShowSourceRecord)
        {
            action(JKFOpenInOutlook)
            {
                ApplicationArea = All;
                Caption = 'Åbn i Outlook';
                ToolTip = 'Downloader mailen som en .eml-kladde med modtagere, emne og vedhæftede filer (tom brødtekst), som kan åbnes i Outlook.';
                Image = Email;

                trigger OnAction()
                var
                    EmlExport: Codeunit "JKF Email Eml Export";
                begin
                    CurrPage.SaveRecord();
                    EmlExport.DownloadAsEml(GetEmailMessage().GetId());
                end;
            }
        }
    }
}
