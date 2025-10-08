report 50147 "Goods In Label 4x3 WA 50147"
{
    DefaultLayout = Word;
    WordLayout = 'layouts/GI-4x3-WA-01.docx';
    Caption = 'Goods In QR Label 4x3 50147';
    ApplicationArea = All;
    UsageCategory = ReportsAndAnalysis;
    AdditionalSearchTerms = 'IWX,BG,Goods In QR Label 4x3 50147';

    dataset
    {
        dataitem("Warehouse Activity Line"; "Warehouse Activity Line")
        {
            RequestFilterFields = "Activity Type", "No.", "Line No.";

            column(fldBarcodeItem; TempBarcodeItem.Image)
            {
            }
            column(fldBarcodeLot; TempBarcodeLot.Image)
            {
            }
            column(fldBarcodeQty; TempBarcodeQty.Image)
            {
            }
            column(fldBarcodeOrder; TempBarcodeOrder.Image)
            {
            }
            column(fldBarcodeShelf; TempBarcodeShelf.Image)
            {
            }
            column(Item_No_; "Item No.")
            {
            }
            column(Description; Description)
            {
            }
            column(Description_2; "Description 2")
            {
            }
            column(Lot_No_; "Lot No.")
            {
            }
            column(Quantity; Format(abs(Quantity), 0, 0))
            {
            }
            column(Shelf_No_; "Bin Code") //edited from Shelf No 21/04/23
            {
            }
            column(Order_No_; "Source No.")
            {
            }
            column(fldActualQty; MyQtyPrnt)
            {
            }
            column(fldUsrName; MyUsrName)
            {
            }
            column(fldMyShelf; MyShelf)
            {
            }
            column(Expiration_Date; "Expiration Date")
            {
            }
            dataitem("Warehouse Activity Header"; "Warehouse Activity Header")
            {
                DataItemLinkReference = "Warehouse Activity Line";
                DataItemLink = "Source No."=field("Source No.");
                DataItemTableView = sorting("Source No.");

                column(Assigned_User_ID; "Assigned User ID")
                {
                }
                trigger OnAfterGetRecord();
                begin
                    TempHdr:="Warehouse Activity Header";
                    if TempHdr."Assigned User ID" > ' ' then begin
                        MyUsrName:=TempHdr."Assigned User ID";
                    end;
                end;
            }
            trigger OnAfterGetRecord();
            begin
                TempWal:="Warehouse Activity Line";
                if MyQtyPrnt = 0 then begin
                    MyQtyPrnt:=TempWal.Quantity;
                end;
                if MyShelf = '' then begin
                    MyShelf:=TempWal."Bin Code"; // edited to replace Shelf No with Bin Code 21/04/23
                end;
                cuBarcodeManager.GenerateQRBarcode(TempBarcodeItem, TempWal."Item No.", iBarcodeDotSize);
                cuBarcodeManager.GenerateQRBarcode(TempBarcodeLot, TempWal."Lot No.", iBarcodeDotSize);
                cuBarcodeManager.GenerateQRBarcode(TempBarcodeQty, Format(abs(MyQtyPrnt), 0, 0), iBarcodeDotSize);
                cuBarcodeManager.GenerateQRBarcode(TempBarcodeOrder, TempWal."Source No.", iBarcodeDotSize);
                cuBarcodeManager.GenerateQRBarcode(TempBarcodeShelf, MyShelf, iBarcodeDotSize);
            end;
        }
    }
    requestpage
    {
        //SaveValues = true;
        layout
        {
            area(content)
            {
                group(options)
                {
                    Caption = 'Print Options';

                    field(fldQtyPrnt; MyQtyPrnt)
                    {
                        Caption = 'Quantity';
                        ApplicationArea = All;
                        ToolTip = 'The quantity to display on the label can be entered here and overrides the quantity on the Put-Away line. Leave it at 0 to use the value on the Put-Away line.';
                        Visible = true;
                    }
                    field(fldUserName; MyUsrName)
                    {
                        Caption = 'Your Name';
                        ApplicationArea = All;
                        ToolTip = 'Type your unique name or ID here. (Name part of your enail addresse is good.)';
                        Visible = true;
                    }
                    field(fldShelf; MyShelf)
                    {
                        Caption = 'Bin Code';
                        ApplicationArea = All;
                        ToolTip = 'Use this field to override a blank or incorrect value on the Put-Away Line.)';
                        Visible = true;
                    }
                }
            }
        }
        actions
        {
        }
    }
    labels
    {
    }
    trigger OnInitReport();
    begin
        iBarcodeDotSize:=2;
        MyTotPrnt:=1;
        MyQtyPrnt:="Warehouse Activity Line"."Qty. to Handle";
        MyUsrName:="Warehouse Activity Header"."Assigned User ID";
        MyShelf:='';
        CLEAR(TempBarcodeItem);
        CLEAR(TempBarcodeLot);
        CLEAR(TempBarcodeQty);
        CLEAR(TempBarcodeOrder);
        CLEAR(TempBarcodeShelf);
    //Message(myString);
    end;
    /*
        trigger OnPreReport();
        begin

        end;
    */
    var myString: Text[1024];
    MyTotPrnt: Integer;
    MyQtyPrnt: Integer;
    MyUsrName: Text[30];
    MyShelf: Text[30];
    TempWal: Record "Warehouse Activity Line" temporary;
    TempHdr: Record "Warehouse Activity Header" temporary;
    TempBarcodeItem: Record "IWX Barcode" temporary;
    TempBarcodeLot: Record "IWX Barcode" temporary;
    TempBarcodeQty: Record "IWX Barcode" temporary;
    TempBarcodeOrder: Record "IWX Barcode" temporary;
    TempBarcodeShelf: Record "IWX Barcode" temporary;
    cuBarcodeManager: Codeunit "IWX Library - Barcode Gen";
    Max_Weight_CaptionLbl: Label 'Max Weight:';
    iBarcodeDotSize: Integer;
    iBarcodeMultiplier: Integer;
    iBarcodeImagesize: enum "IWX Barcode Image Size";
}
