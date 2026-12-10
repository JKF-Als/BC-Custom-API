permissionset 50283 "JKF ITEM COPY API"
{
    Assignable = true;
    Caption = 'JKF Item Copy API';
    // Add to a user that already has the standard permissions to create items
    // and the related data being copied (units of measure, dimensions, attributes, ...).
    Permissions =
        page "JKF Item Copy API" = X,
        codeunit "JKF Item Copy" = X,
        codeunit "Copy Item" = X;
}
