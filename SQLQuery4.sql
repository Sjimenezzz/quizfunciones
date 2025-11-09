USE Traduccionquiz;
GO


CREATE FUNCTION fn_TraducirFrase (
    @Frase NVARCHAR(255),
    @IdiomaDestino VARCHAR(50)
)
RETURNS @Resultado TABLE (
    PalabraOriginal NVARCHAR(255),
    Traduccion NVARCHAR(255),
    Idioma NVARCHAR(50)
)
AS
BEGIN
    DECLARE @pos INT = 1;
    DECLARE @nextPos INT;
    DECLARE @palabra NVARCHAR(255);
    DECLARE @idIdioma INT;

    --para conseguir el ID del idioma 
    SELECT @idIdioma = Id FROM Idioma WHERE Idioma = @IdiomaDestino;

    IF @idIdioma IS NULL
    BEGIN
        INSERT INTO @Resultado VALUES ('Idioma no encontrado', NULL, @IdiomaDestino);
        RETURN;
    END

    -- Separar la frase palabra por palabra 
    WHILE @pos <= LEN(@Frase)
    BEGIN
        SET @nextPos = CHARINDEX(' ', @Frase, @pos);
        IF @nextPos = 0 SET @nextPos = LEN(@Frase) + 1;

        SET @palabra = LTRIM(RTRIM(SUBSTRING(@Frase, @pos, @nextPos - @pos)));

        -- traducción de cada palabra
        INSERT INTO @Resultado (PalabraOriginal, Traduccion, Idioma)
        SELECT
            f.Texto AS PalabraOriginal,
            t.Texto AS Traduccion,
            i.Idioma
        FROM Frase f
        JOIN Traduccion t ON f.Id = t.IdFrase
        JOIN Idioma i ON t.IdIdioma = i.Id
        WHERE f.Texto = @palabra AND i.Id = @idIdioma;

        SET @pos = @nextPos + 1;
    END

    RETURN;
END;
GO
