class Urls {
  static const baseUrl = "http://72.167.133.99/sotralwebapi/api";

  // User
  static const getDouchette = "$baseUrl/getdouchette";
  static const connexion = "$baseUrl/connexionlogin";
  static const getBus = "$baseUrl/getbus";
  static const getKiosque = "$baseUrl/getkiosque";
  static const firstmission = "$baseUrl/getfirstmissionbusdetail";
  static const getcourseparticipants = "$baseUrl/getcourseparticipants";
  static const getfirstcourse = "$baseUrl/getfirstcourse";
  static const startcourse = "$baseUrl/startcourse";
  static const resetpasswordagent = "$baseUrl/resetpasswordagent";
  static const lastmissionbus = "$baseUrl/getlastmissionbus";
  static const validateTicket = "$baseUrl/validticket";
  static const validateTicketNum = "$baseUrl/validticketnum";
  static const venteTicketNum = "$baseUrl/venteticketnum";
  static const venteTicketImp = "$baseUrl/venteticketimp";
  static const endcourse = "$baseUrl/endcourse";
  static const getTypeLigne = "$baseUrl/gettypeligne";
  static const controlTicketNum = "$baseUrl/controlticketnum";
  static const controlTicketImp = "$baseUrl/controlticket";
  static const getTicketInfos = "$baseUrl/getticketinfobycourse";
  static const modificationInfoClientByPuce =
      "$baseUrl/modificationinfoclientbypuce";
  static const getuserinfobyphone = "$baseUrl/getuserinfobyphone";
  static const setphonenumber = "$baseUrl/setphonenumber";
  static const remplacementpuce = "$baseUrl/remplacementpuce";

  static const getLastMissionKiosque = "$baseUrl/getlastmissionkiosque";
  static const getFirstMissionKiosque = "$baseUrl/getfirstmissionkiosque";
  static const startMissionKiosque = "$baseUrl/startmissionkiosque";
  static const endMissionKiosque = "$baseUrl/endmissionkiosque";
  static const activationdesactivation = "$baseUrl/activationdesactivation";
  static const remplacerPuce = "$baseUrl/remplacerpuce";

  static const getInfoByVenteTicketKiosque =
      "$baseUrl/getinfobyventeticketkiosque";
  static const getInfoByVenteTicketBus = "$baseUrl/getinfobyventeticket";
  static const getTagId = "$baseUrl/gettagid";
  static const getUserInfoByPuce = "$baseUrl/getuserinfobypuce";
  static const gettodaylistmissionbus = "$baseUrl/gettodaylistmissionbus";
  static const gettodaylistmissionkiosque =
      "$baseUrl/gettodaylistmissionkiosque";
  static const gettodaylistcourses = "$baseUrl/gettodaylistcourses";
  static const getHistoVenteByMission = "$baseUrl/GetHistoVenteByMission";
  static const getListTicketValidation = "$baseUrl/GetListTicketValidation";

  static const getinfobypaymentid = "$baseUrl/getinfobypaymentid";
  static const paymentNV = "$baseUrl/GetListpaiementsNonValides";
  static const sosRequest = "$baseUrl/InitReclamationPaiement";
  static const reclamations = "$baseUrl/ListeReclamations";
  static const addFraudticketimp = "$baseUrl/addfraudticketimp";
  static const getAmountEspeceByAgent = "$baseUrl/getamountespecebyagent";
  static const getnbrepuceslieesagent = "$baseUrl/getnbrepuceslieesagent";

  static const getPuceByTagId = "$baseUrl/GetPuceByTagId";
  static const getPuceByNumPuce = "$baseUrl/GetPuceByNumPuce";
}
