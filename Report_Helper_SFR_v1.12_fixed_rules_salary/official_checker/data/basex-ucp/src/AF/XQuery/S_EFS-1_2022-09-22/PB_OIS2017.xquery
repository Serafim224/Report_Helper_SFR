declare default element namespace 'http://пф.рф/ЕФС-1/2022-09-22';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace ЕФС = "http://пф.рф/ВС/ЕФС/2022-09-22";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace АФ = "http://пф.рф/АФ/2018-12-07";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
<БлокПроверок ID="ВС.Б-ОИС2017.1" name="Блок общих проверок по БД документов ИС2017">
<Проверка ID="2">
<Описание>Указанный лицевой счет ЗЛ упразднен</Описание>
<РезультатЗапроса>
{
'0'}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>

