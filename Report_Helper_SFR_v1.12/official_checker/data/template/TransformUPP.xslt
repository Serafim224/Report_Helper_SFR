<?xml version="1.0" encoding="UTF-8"?>
<!-- @author Alexander Golomazov &lt;Alexander.Golomazov@redsys.ru&gt; -->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" exclude-result-prefixes="xs" version="2.0">
    <xsl:output method="xml" version="1.0" encoding="UTF-8" indent="yes"/>
    <!-- Копировать всё -->
    <xsl:template match="node() | @*">
        <xsl:copy>
            <xsl:apply-templates select="node() | @*"/>
        </xsl:copy>
    </xsl:template>

    <!-- Удалить БлокПроверок и Проверка, если они не содержат ошибок  -->
    <xsl:template match="//*[local-name()='БлокПроверок' and not(.//*[local-name()='Ошибки'])]"/>
    
    <xsl:template match="//*[local-name()='Проверка' and not(./*[local-name()='Ошибки'])]"/>
</xsl:stylesheet>