/// <summary>
/// Skrive-API: appen POST'er hertil. Posten indsættes og behandles i samme kald.
///   UnplannedMove: itemNumber, locationCode, binCode, newLocationCode, newBinCode, quantity
///                  (+ serialNumbers "SN1|SN2" for serienummervarer, lotNumber for lotvarer)
///   UnplannedCount: itemNumber, locationCode, binCode, unitOfMeasureCode, quantity (optalt antal)
///                  -> resultText (difference er bogført via lageropgørelseskladde)
///   PickLine:      activityNumber, activityLineNumber, quantity, registerId  (gemmes som "Afventer")
///   PickRegister:  activityNumber, registerId, lineNumbers  (registrerer de afventende linjer med samme
///                  registerId; lineNumbers = kun disse linjer, så appen kan bogføre det der ikke fejler)
///   PickRefreshBins: activityNumber, skipLineNumbers  (tag-linjer hvis placering ikke længere
///                  har nok, får ny placering; quantity = antal ændrede linjer, resultText = besked)
///   AttachPhoto:   sourceNumber (salgsordrenr.), fileName, fileContentBase64
///                  -> vedhæftes salgsordren, eller den bogførte salgsfaktura hvis ordren er bogført.
///                  documentNumber = ordre-/fakturanr., attachedTo = 'Salgsordre' / 'Bogført salgsfaktura'
///   CountLine:     journalTemplateName, journalBatchName, journalLineNumber, quantity (optalt antal)
///                  -> "Antal (optalt)" på linjen i lageropgørelseskladden. Kladden bogføres i BC.
///   CountAddLine:  journalTemplateName, journalBatchName, itemNumber, variantCode, unitOfMeasureCode,
///                  locationCode, binCode, quantity -> ny linje i kladden; journalLineNumber = linjenr.
///   CountPost:     journalTemplateName, journalBatchName -> bogfører de linjer, der er talt med scanneren
///                  (resten bliver i kladden). quantity = antal bogførte linjer, resultText = besked.
/// </summary>
page 50347 "JKF API Transactions"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'scanner';
    APIVersion = 'v1.0';
    EntityName = 'transaction';
    EntitySetName = 'transactions';
    EntityCaption = 'Scanner-transaktion';
    EntitySetCaption = 'Scanner-transaktioner';
    SourceTable = "JKF Scanner Transaction";
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(entryNumber; Rec."Entry No.") { Editable = false; }
                field(type; Rec.Type) { }
                field(status; Rec.Status) { Editable = false; }
                field(itemNumber; Rec."Item No.") { }
                field(variantCode; Rec."Variant Code") { }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { }
                field(quantity; Rec.Quantity) { }
                field(locationCode; Rec."Location Code") { }
                field(binCode; Rec."Bin Code") { }
                field(newLocationCode; Rec."New Location Code") { }
                field(newBinCode; Rec."New Bin Code") { }
                field(activityNumber; Rec."Activity No.") { }
                field(activityLineNumber; Rec."Activity Line No.") { }
                field(packageNumber; Rec."Package No.") { }
                field(serialNumbers; Rec."Serial Nos.") { }
                field(lotNumber; Rec."Lot No.") { }
                field(documentNumber; Rec."Document No.") { Editable = false; }
                field(userId; Rec."User ID") { Editable = false; }
                field(deviceId; Rec."Device Id") { }
                field(processedAt; Rec."Processed At") { Editable = false; }
                field(skipLineNumbers; Rec."Skip Line Nos.") { }
                field(resultText; Rec."Result Text") { Editable = false; }
                field(sourceNumber; Rec."Source No.") { }
                field(fileName; Rec."File Name") { }
                field(attachedTo; Rec."Source Table Caption") { Editable = false; }
                field(fileContentBase64; FileContentBase64) { }
                field(journalTemplateName; Rec."Journal Template Name") { }
                field(journalBatchName; Rec."Journal Batch Name") { }
                field(journalLineNumber; Rec."Journal Line No.") { }
                field(registerId; Rec."Register Id") { }
                field(lineNumbers; Rec."Line Nos.") { }
            }
        }
    }

    var
        // Billedet (vedhæft billede) gemmes ikke i transaktionen, kun som vedhæftet fil.
        FileContentBase64: Text;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        ScannerMgt: Codeunit "JKF Scanner Mgt.";
    begin
        Rec.Insert(true);
        ScannerMgt.SetFileContent(FileContentBase64);
        ScannerMgt.Process(Rec);
        exit(false);
    end;
}
