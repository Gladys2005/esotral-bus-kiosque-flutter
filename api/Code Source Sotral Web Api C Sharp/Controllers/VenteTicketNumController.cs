using Newtonsoft.Json;
using RestSharp;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Http;
using System.Web.Mvc;

namespace SotralWebApi.Controllers
{
    public class VenteTicketNumController : ApiController
    {
        // GET api/<controller>
        public IEnumerable<string> Get()
        {
            return new string[] { "value1", "value2" };
        }

        // GET api/<controller>/5
        public string Get(int id)
        {
            return "value";
        }

        public class PaymentID
        {
            public string payment_ID { get; set; }
        }

        struct MyInfo
        {
            public string tx_reference { get; set; }
            public string status { get; set; }

        }

        struct MyInfo_2
        {
            public string tx_reference { get; set; }
            public string status { get; set; }
            public string payment_reference { get; set; }
            public string datetime { get; set; }
        }

        public class TmoneyResponse
        {
            [JsonProperty("total")]
            public int Total { get; set; }

            [JsonProperty("data")]
            public List<TransactionData> Data { get; set; }
        }

        public class TransactionData
        {
            [JsonProperty("refTmoney")]
            public string RefTmoney { get; set; }

            // This handles the key with the trailing space
            [JsonProperty("dateHeureTmoney")]
            public string DateHeureTmoney { get; set; }

            [JsonProperty("idRequete")]
            public string IdRequete { get; set; }

            [JsonProperty("statutRequete")]
            public string StatutRequete { get; set; }

            [JsonProperty("typeRequete")]
            public string TypeRequete { get; set; }

            [JsonProperty("dateHeureRequete")]
            public string DateHeureRequete { get; set; }

            [JsonProperty("refCommande")]
            public string RefCommande { get; set; }

            [JsonProperty("montant")]
            public int Montant { get; set; }

            [JsonProperty("numeroClient")]
            public string NumeroClient { get; set; }

            [JsonProperty("idPartenaire")]
            public string IdPartenaire { get; set; }

            [JsonProperty("nomPartenaire")]
            public string NomPartenaire { get; set; }
        }

        public class TmoneyLogin
        {
            //public Dictionary<string, TokenData> data { get; set; } 
            public Dictionary<string, TokenStatus> status { get; set; }

        }


        struct MyInfo_SMS
        {
            public string status { get; set; }
            public string messageid { get; set; }
            public string credits { get; set; }
            public string status_desc { get; set; }

        }

        public class TokenStatus
        {
            public string code { get; set; }
            public string message { get; set; }
            public string description { get; set; }

        }

        public class TokenData
        {
            public string token { get; set; }
        }


        public class ApiTmoneyDebitResponse
        {
            public string code { get; set; }
            public string message { get; set; }
            public string idRequete { get; set; }

        }


        public class Status
        {
            public string StatusCode { get; set; }
            public string StatusMessage { get; set; }
        }


        // POST api/<controller>
        public JsonResult Post(string course_id, string mission_kiosque_detail_id,string tag_id, string num_client_payeur, string nombre, string type_ligne, string agent_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var StatusList = new List<Status>();
            string user_id = "";
            var PaymentIDList = new List<PaymentID>();
            var guid = Guid.NewGuid().ToString();
            string payment_ID = "vtn" + guid.Replace("-", "").Substring(1, 7);
            int used_price = 0;
            string tx_reference = "";
            string status = "";
            string ClientToken = ConfigurationManager.AppSettings["ClientToken"];
            string ApiLink = ConfigurationManager.AppSettings["ApiLink"];
            var statuspuce = "";
            string libelle_typeticket = "";
            if (type_ligne == "1")
            { libelle_typeticket = "ordinaire(s)"; }
            else
            { libelle_typeticket = "étudiant(s)"; }

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
            SqlConnection conn1 = new SqlConnection(connString);
            conn1.Open();
            SqlCommand cmd32 = conn1.CreateCommand();
            cmd32.CommandText = "select status from Puces_NFC where tag_id_puce = '" + tag_id + "'";
            cmd32.CommandType = System.Data.CommandType.Text;
            cmd32.CommandTimeout = 0;
            SqlDataReader rd32 = cmd32.ExecuteReader();
            if (!rd32.HasRows)
            {
            }
            else
            {

                while (rd32.Read())
                {
                    statuspuce = rd32["status"].ToString().Trim();
                }

            }
            conn1.Close();

            if (statuspuce != "True")
            {
                StatusList.Add(new Status { StatusCode = "400", StatusMessage = "Puce inactive" });
                return new JsonResult()
                {
                    Data = StatusList,
                    JsonRequestBehavior = JsonRequestBehavior.AllowGet
                };

            }
            else
            {
                SqlConnection conn0 = new SqlConnection(connString);
                conn0.Open();
                SqlCommand cmd0 = conn0.CreateCommand();
                cmd0.CommandText = "SELECT tarif_course as valeur FROM type_ligne where id='" + type_ligne + "'";
                cmd0.CommandType = System.Data.CommandType.Text;
                cmd0.CommandTimeout = 0;
                SqlDataReader rd0 = cmd0.ExecuteReader();
                if (!rd0.HasRows)
                {
                }
                else
                {
                    while (rd0.Read())
                    {
                        used_price = int.Parse(rd0["valeur"].ToString().Trim().Replace(".000000", ""));
                    }
                }
                conn0.Close();


                SqlConnection conn = new SqlConnection(connString);
                conn.Open();
                SqlCommand cmd1 = conn.CreateCommand();
                cmd1.CommandText = "select id from users where puce=(select numero_puce from Puces_NFC where  tag_id_puce='" + tag_id + "')";
                cmd1.CommandType = System.Data.CommandType.Text;
                cmd1.CommandTimeout = 0;
                SqlDataReader rd1 = cmd1.ExecuteReader();
                if (!rd1.HasRows)
                {
                    //StatusList.Add(new Status { StatusCode = "300", StatusMessage = "Informations incorrectes" });
                }
                else
                {
                    while (rd1.Read())
                    {
                        user_id = rd1["id"].ToString().Trim();
                    }
                }
                conn.Close();
                int montant = used_price * int.Parse(nombre);
                string mode_paiement = "Especes";
                string payment_ID_final = "";


                if (num_client_payeur != null)
                {
                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
                    string str6 = "vtn" + guid.Replace("-", "").Substring(1, 11);
                    string str7 = "REF-" + guid.Replace("-", "").Substring(1, 10);
                    montant = used_price * int.Parse(nombre);
                    mode_paiement = "TMONEY";
                    try
                    {
                        var clientNew = new RestClient(ApiLink);
                        var request = new RestRequest(Method.POST);
                        request.AddHeader("accept", "application/json");
                        request.AddHeader("content-type", "application/json");
                        if (num_client_payeur.Substring(0, 2) == "70" || num_client_payeur.Substring(0, 2) == "71" || num_client_payeur.Substring(0, 2) == "72" || num_client_payeur.Substring(0, 2) == "73" || num_client_payeur.Substring(0, 2) == "90" || num_client_payeur.Substring(0, 2) == "91" || num_client_payeur.Substring(0, 2) == "92" || num_client_payeur.Substring(0, 2) == "93")
                            {
                                mode_paiement = "TMONEY";
                                string responseDebitText = "";

                                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
                                guid = Guid.NewGuid().ToString();
                                string idrequete = "vtn" + guid.Replace("-", "").Substring(1, 11);
                                payment_ID_final = idrequete;
                                payment_ID = "REF-" + guid.Replace("-", "").Substring(1, 10);
                                string numero_client = num_client_payeur;
                                tx_reference = "";
                                status = "";
                                ClientToken = File.ReadAllText(@"C:\inetpub\wwwroot\SOTRALWEBAPI\UploadedFiles\token.txt");
                                ApiLink = ConfigurationManager.AppSettings["ApiLink"];
                                string ApiTmoneyToken = ConfigurationManager.AppSettings["ApiTmoneyToken"];
                                string ApiTmoneyDebit = ConfigurationManager.AppSettings["ApiTmoneyDebit"];
                                string ApiTmoneyCredit = ConfigurationManager.AppSettings["ApiTmoneyCredit"];
                                string ApiCheckDebit = ConfigurationManager.AppSettings["ApiCheckDebit"];
                                string ApiSMSLink = ConfigurationManager.AppSettings["ApiSMSLink"];
                                string nomUtilisateur = ConfigurationManager.AppSettings["nomUtilisateur"];
                                string motDePasse = ConfigurationManager.AppSettings["motDePasse"];
                                try
                                {

                                    var clientDebit = new RestClient(ApiTmoneyDebit);
                                    var requestDebit = new RestRequest(Method.POST);
                                    requestDebit.AddHeader("accept", "application/json");
                                    requestDebit.AddHeader("content-type", "application/json");
                                    requestDebit.AddHeader("Authorization", ClientToken);
                                    requestDebit.AddParameter("application/json", "{\"numeroClient\": \"228" + num_client_payeur + "\",\"montant\":" + montant + ", \"refCommande\": \"" + payment_ID + "\",\"idRequete\": \"" + idrequete + "\", \"dateHeureRequete\": \"" + DateTime.Now.ToString("yyyy/MM/dd HH:mm:ss") + "\",\"description\": \"TMONEY\" }", ParameterType.RequestBody);

                                    IRestResponse responseDebit = clientDebit.Execute(requestDebit);

                                    if (responseDebit.ResponseStatus.ToString() == "Completed")
                                    {
                                        conn.Open();
                                        SqlCommand cmd24341 = conn.CreateCommand();
                                        cmd24341.CommandText = "insert into paiements_tmoney values ('test','test','test',GETUTCDATE()) ";
                                        cmd24341.CommandType = System.Data.CommandType.Text;
                                        cmd24341.ExecuteNonQuery();
                                        conn.Close();

                                        ApiTmoneyDebitResponse ApiTmoneyDebitResponse = JsonConvert.DeserializeObject<ApiTmoneyDebitResponse>(responseDebit.Content);
                                        string code = ApiTmoneyDebitResponse.code;
                                        responseDebitText = code;
                                        string message = ApiTmoneyDebitResponse.message;
                                        string idRequete = ApiTmoneyDebitResponse.idRequete;

                                        conn.Open();
                                        SqlCommand cmd2434 = conn.CreateCommand();
                                        cmd2434.CommandText = "insert into paiements_tmoney values ('" + code + "','" + message + "','" + idRequete + "',GETUTCDATE()) ";
                                        cmd2434.CommandType = System.Data.CommandType.Text;
                                        cmd2434.ExecuteNonQuery();
                                        conn.Close();


                                        if (code != "2000")
                                        {

                                            conn.Open();
                                            SqlCommand cmd24343 = conn.CreateCommand();
                                            cmd24343.CommandText = "insert into paiements_tmoney values ('test1','test1','test1',GETUTCDATE()) ";
                                            cmd24343.CommandType = System.Data.CommandType.Text;
                                            cmd24343.ExecuteNonQuery();
                                            conn.Close();

                                            var clientLoginAfterExpired = new RestClient(ApiTmoneyToken);
                                            var requestLoginAfterExpired = new RestRequest(Method.POST);
                                            requestLoginAfterExpired.AddHeader("accept", "application/json");
                                            requestLoginAfterExpired.AddHeader("content-type", "application/json");
                                            requestLoginAfterExpired.AddParameter("application/json", "{\"nomUtilisateur\":\"" + nomUtilisateur + "\",\"motDePasse\":\"" + motDePasse + "\"}", ParameterType.RequestBody);

                                            IRestResponse responseLoginAfterExpired = clientLoginAfterExpired.Execute(requestLoginAfterExpired);
                                            if (responseLoginAfterExpired.ResponseStatus.ToString() == "Completed")
                                            {
                                                conn.Open();
                                                SqlCommand cmd243432 = conn.CreateCommand();
                                                cmd243432.CommandText = "insert into paiements_tmoney values ('testok','testok','testok',GETUTCDATE()) ";
                                                cmd243432.CommandType = System.Data.CommandType.Text;
                                                cmd243432.ExecuteNonQuery();
                                                conn.Close();

                                                Dictionary<string, dynamic> covernt = JsonConvert.DeserializeObject<Dictionary<string, dynamic>>(responseLoginAfterExpired.Content);
                                                TokenStatus TokenStatus = JsonConvert.DeserializeObject<TokenStatus>(covernt["statut"].ToString());
                                                TokenData TokenData = JsonConvert.DeserializeObject<TokenData>(covernt["data"].ToString());
                                                string codeLoginAfterExpired = TokenStatus.code;
                                                string tokenLoginAfterExpired = TokenData.token;
                                                //docPath = Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments);
                                                File.WriteAllText(Path.Combine(@"C:\inetpub\wwwroot\SOTRALWEBAPI\UploadedFiles\token.txt"), tokenLoginAfterExpired);

                                                var guid2 = Guid.NewGuid().ToString();
                                                string idrequete2 = "vtn" + guid2.Replace("-", "").Substring(1, 11);
                                                payment_ID_final = idrequete2;
                                                string payment_ID2 = "REF-" + guid2.Replace("-", "").Substring(1, 10);

                                                var clientDebitAfterExpiration = new RestClient(ApiTmoneyDebit);
                                                var requestDebitAfterExpiration = new RestRequest(Method.POST);
                                                requestDebitAfterExpiration.AddHeader("accept", "application/json");
                                                requestDebitAfterExpiration.AddHeader("content-type", "application/json");
                                                requestDebitAfterExpiration.AddHeader("Authorization", tokenLoginAfterExpired);
                                                requestDebitAfterExpiration.AddParameter("application/json", "{\"idRequete\":\"" + idrequete2 + "\",\"numeroClient\":\"228" + num_client_payeur + "\",\"montant\":" + montant + ",\"refCommande\":\"" + payment_ID2 + "\",\"dateHeureRequete\":\"" + DateTime.Now.ToString("yyyy/MM/dd HH:mm:ss") + "\",\"description\":\"TMONEY \"}", ParameterType.RequestBody);

                                                IRestResponse responseDebitAfterExpiration = clientDebitAfterExpiration.Execute(requestDebitAfterExpiration);
                                                if (responseDebitAfterExpiration.ResponseStatus.ToString() == "Completed")
                                                {
                                                    ApiTmoneyDebitResponse ApiTmoneyDebitResponseDebitAfterExpiration = JsonConvert.DeserializeObject<ApiTmoneyDebitResponse>(responseDebitAfterExpiration.Content);
                                                    string codeDebitAfterExpiration = ApiTmoneyDebitResponseDebitAfterExpiration.code;
                                                    string messageDebitAfterExpiration = ApiTmoneyDebitResponseDebitAfterExpiration.message;
                                                    string idRequeteDebitAfterExpiration = ApiTmoneyDebitResponseDebitAfterExpiration.idRequete;

                                                    conn.Open();
                                                    SqlTransaction transaction;
                                                    transaction = conn.BeginTransaction("SampleTransaction");
                                                    SqlCommand cmd100 = conn.CreateCommand();
                                                    cmd100.Connection = conn;
                                                    cmd100.Transaction = transaction;
                                                    try
                                                    {
                                                        cmd100.CommandText = "insert into paiementussd values ('" + idrequete2 + "','" + payment_ID2 + "',null,GETUTCDATE(),'228" + numero_client + "','" + nombre + "'," + libelle_typeticket + "','" + montant + "','TMONEY',null,null,null,null,null,null,null,null)";
                                                        cmd100.ExecuteNonQuery();

                                                        cmd100.CommandText = "update paiementussd set codeReturn='" + codeDebitAfterExpiration + "',token='" + ClientToken + "', messageReturn='" + messageDebitAfterExpiration + "' where idRequete='" + idRequeteDebitAfterExpiration + "'";
                                                        cmd100.ExecuteNonQuery();

                                                        cmd100.CommandText = "insert into paiementmobilevtn values ('" + idrequete2 + "','" + payment_ID2 + "',getutcdate(),'" + num_client_payeur + "','" + used_price * int.Parse(nombre) + "','" + agent_id + "','" + user_id + "','" + type_ligne + "','" + nombre + "','" + course_id + "', '" + mission_kiosque_detail_id + "','') ";
                                                        cmd100.ExecuteNonQuery();

                                                        cmd100.CommandText = "insert into paiements_tmoney values ('test_paiement_termine','test_paiement_termine','test_paiement_termine',GETUTCDATE()) ";
                                                        cmd100.ExecuteNonQuery();

                                                        transaction.Commit();
                                                        //Console.WriteLine("Both records are written to database.");
                                                        result[0] = "OK";

                                                    }
                                                    catch (Exception ex)
                                                    {
                                                        //Console.WriteLine("Commit Exception Type: {0}", ex.GetType());
                                                        //Console.WriteLine("  Message: {0}", ex.Message);
                                                        try
                                                        {
                                                            transaction.Rollback();
                                                        }
                                                        catch (Exception ex2)
                                                        {
                                                            Console.WriteLine("Rollback Exception Type: {0}", ex2.GetType());
                                                            Console.WriteLine("  Message: {0}", ex2.Message);
                                                        }
                                                    }
                                                    conn.Close();

                                                }
                                            }
                                        }
                                        else
                                        {

                                            conn.Open();
                                            SqlTransaction transaction;
                                            transaction = conn.BeginTransaction("SampleTransaction");
                                            SqlCommand cmd200 = conn.CreateCommand();
                                            cmd200.Connection = conn;
                                            cmd200.Transaction = transaction;
                                            try
                                            {
                                                cmd200.CommandText = "insert into paiements_tmoney values ('test_suite','test_suite','test_suite',GETUTCDATE()) ";
                                                cmd200.ExecuteNonQuery();

                                                cmd200.CommandText = "insert into paiementussd values ('" + idrequete + "','" + payment_ID + "',null,GETUTCDATE(),'228" + num_client_payeur + "','" + nombre + "','" + libelle_typeticket + "','" + (used_price * int.Parse(nombre)).ToString() + "','TMONEY',null,null,null,null,null,null,'" + ClientToken + "',null)";
                                                cmd200.ExecuteNonQuery();

                                                cmd200.CommandText = "insert into paiementmobilevtn values ('" + idrequete + "','" + payment_ID + "',getutcdate(),'" + num_client_payeur + "','" + used_price * int.Parse(nombre) + "','" + agent_id + "','" + user_id + "','" + type_ligne + "','" + nombre + "','" + course_id + "', '" + mission_kiosque_detail_id + "','') ";
                                                cmd200.ExecuteNonQuery();

                                                cmd200.CommandText = "update paiementussd set codeReturn='" + code + "',token='" + ClientToken + "', messageReturn='" + message + "' where idRequete='" + idRequete + "'";
                                                cmd200.ExecuteNonQuery();

                                                cmd200.CommandText = "insert into paiements_tmoney values ('test_paiement_termine','test_paiement_termine','test_paiement_termine',GETUTCDATE()) ";
                                                cmd200.ExecuteNonQuery();

                                                transaction.Commit();
                                                //Console.WriteLine("Both records are written to database.");
                                                result[0] = "OK";

                                            }
                                            catch (Exception ex)
                                            {
                                                //Console.WriteLine("Commit Exception Type: {0}", ex.GetType());
                                                //Console.WriteLine("  Message: {0}", ex.Message);
                                                try
                                                {
                                                    transaction.Rollback();
                                                }
                                                catch (Exception ex2)
                                                {
                                                    Console.WriteLine("Rollback Exception Type: {0}", ex2.GetType());
                                                    Console.WriteLine("  Message: {0}", ex2.Message);
                                                }
                                            }
                                            conn.Close();

                                        }


                                    }
                                }
                                catch (Exception e)
                                {
                                    //File.WriteAllText(Path.Combine("@C:\\inetpub\\wwwroot\\SOTRALWEBAPI\\UploadedFiles\\token.txt"), e.ToString());
                                    conn.Open();
                                    SqlCommand cmd243 = conn.CreateCommand();
                                    cmd243.CommandText = "insert into paiements_tmoney values ('" + e.ToString() + "','" + e.ToString() + "','" + e.ToString() + "',GETUTCDATE()) ";
                                    cmd243.CommandType = System.Data.CommandType.Text;
                                    cmd243.ExecuteNonQuery();
                                    conn.Close();


                                }

                            PaymentIDList.Add(new PaymentID { payment_ID = payment_ID_final });


                            Task task2 = new Task(() =>
                                {
                                    mode_paiement = "TMONEY";

                                    Thread.Sleep(60000);
                                    result = new string[15];
                                    ApiCheckDebit = ConfigurationManager.AppSettings["ApiCheckDebit"];
                                    ApiTmoneyToken = ConfigurationManager.AppSettings["ApiTmoneyToken"];
                                    nomUtilisateur = ConfigurationManager.AppSettings["nomUtilisateur"];
                                    motDePasse = ConfigurationManager.AppSettings["motDePasse"];
                                    ClientToken = "";
                                    libelle_typeticket = "";
                                    type_ligne = "";
                                    string phonepayeur = "";
                                    string montant_verif = "";
                                    string payment_ID2 = "";
                                    agent_id = "";
                                    mission_kiosque_detail_id = "";
                                    course_id = "";

                                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

                                    connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
                                    SqlConnection conn3 = new SqlConnection(connString);
                                    conn3.Open();
                                    SqlCommand cmd3 = conn3.CreateCommand();
                                    cmd3.CommandText = "select nombre, agent_id,phonepayeur,montant,mission_kiosque_detail_id, user_id, type_ligne,course_id from paiementmobilevtn where info_json='" + payment_ID_final + "' and ref_operation is null";
                                    cmd3.CommandType = System.Data.CommandType.Text;
                                    cmd3.CommandTimeout = 0;
                                    SqlDataReader rd3 = cmd3.ExecuteReader();
                                    if (!rd3.HasRows)
                                    {
                                    }
                                    else
                                    {
                                        while (rd3.Read())
                                        {
                                            nombre = rd3["nombre"].ToString().Trim();
                                            agent_id = rd3["agent_id"].ToString().Trim();
                                            user_id = rd3["user_id"].ToString().Trim();
                                            type_ligne = rd3["type_ligne"].ToString().Trim();
                                            phonepayeur = "228" + rd3["phonepayeur"].ToString().Trim();
                                            mission_kiosque_detail_id = rd3["mission_kiosque_detail_id"].ToString().Trim();
                                            montant_verif = rd3["montant"].ToString().Trim();
                                            course_id = rd3["course_id"].ToString().Trim();
                                        }
                                    }
                                    conn3.Close();

                                    if (phonepayeur != "")
                                    {

                                        try
                                        {
                                            ClientToken = System.IO.File.ReadAllText(@"C:\inetpub\wwwroot\SOTRALWEBAPI\UploadedFiles\token.txt");
                                            var clientDebit = new RestClient(ApiCheckDebit + "?idRequete=" + payment_ID_final);
                                            var requestDebit = new RestRequest(Method.GET);
                                            requestDebit.AddHeader("accept", "application/json");
                                            requestDebit.AddHeader("content-type", "application/json");
                                            requestDebit.AddHeader("Authorization", ClientToken);

                                            IRestResponse responseDebit = clientDebit.Execute(requestDebit);

                                            conn.Open();
                                            SqlCommand cmd24 = conn.CreateCommand();
                                            cmd24.CommandText = "insert into paiements_tmoney values ('" + responseDebit.ResponseStatus.ToString() + "','test','test',GETUTCDATE()) ";
                                            //cmd24341.CommandText = "insert into paiements_tmoney values ('test','test','test',GETUTCDATE()) ";
                                            cmd24.CommandType = System.Data.CommandType.Text;
                                            cmd24.ExecuteNonQuery();
                                            conn.Close();


                                            if (responseDebit.ResponseStatus.ToString() == "Completed")
                                            {

                                                //ApiTmoneyCheckDebitResponse ApiTmoneyCheckDebitResponse = JsonConvert.DeserializeObject<ApiTmoneyCheckDebitResponse>(responseDebit.Content);
                                                string refTmoney = "";
                                                //string codereturn = ApiTmoneyCheckDebitResponse.code;
                                                if (responseDebit.StatusCode.ToString() != "200")
                                                {
                                                    conn.Open();
                                                    SqlCommand cmd24343 = conn.CreateCommand();
                                                    cmd24343.CommandText = "insert into paiements_tmoney values ('test1','test1','test1',GETUTCDATE()) ";
                                                    cmd24343.CommandType = System.Data.CommandType.Text;
                                                    cmd24343.ExecuteNonQuery();
                                                    conn.Close();

                                                    var clientLoginAfterExpired = new RestClient(ApiTmoneyToken);
                                                    var requestLoginAfterExpired = new RestRequest(Method.POST);
                                                    requestLoginAfterExpired.AddHeader("accept", "application/json");
                                                    requestLoginAfterExpired.AddHeader("content-type", "application/json");
                                                    requestLoginAfterExpired.AddParameter("application/json", "{\"nomUtilisateur\":\"" + nomUtilisateur + "\",\"motDePasse\":\"" + motDePasse + "\"}", ParameterType.RequestBody);

                                                    IRestResponse responseLoginAfterExpired = clientLoginAfterExpired.Execute(requestLoginAfterExpired);
                                                    if (responseLoginAfterExpired.ResponseStatus.ToString() == "Completed")
                                                    {
                                                        conn.Open();
                                                        SqlCommand cmd243432 = conn.CreateCommand();
                                                        cmd243432.CommandText = "insert into paiements_tmoney values ('testok','testok','testok',GETUTCDATE()) ";
                                                        cmd243432.CommandType = System.Data.CommandType.Text;
                                                        cmd243432.ExecuteNonQuery();
                                                        conn.Close();

                                                        Dictionary<string, dynamic> covernt = JsonConvert.DeserializeObject<Dictionary<string, dynamic>>(responseLoginAfterExpired.Content);
                                                        TokenStatus TokenStatus = JsonConvert.DeserializeObject<TokenStatus>(covernt["statut"].ToString());
                                                        TokenData TokenData = JsonConvert.DeserializeObject<TokenData>(covernt["data"].ToString());
                                                        string codeLoginAfterExpired = TokenStatus.code;
                                                        string tokenLoginAfterExpired = TokenData.token;
                                                        //docPath = Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments);
                                                        System.IO.File.WriteAllText(Path.Combine(@"C:\inetpub\wwwroot\SOTRALWEBAPI\UploadedFiles\token.txt"), tokenLoginAfterExpired);
                                                        ClientToken = tokenLoginAfterExpired;

                                                        var clientDebitAfterExpiration = new RestClient(ApiCheckDebit + "?idRequete=" + payment_ID_final);
                                                        var requestDebitAfterExpiration = new RestRequest(Method.GET);
                                                        requestDebitAfterExpiration.AddHeader("accept", "application/json");
                                                        requestDebitAfterExpiration.AddHeader("content-type", "application/json");
                                                        requestDebitAfterExpiration.AddHeader("Authorization", tokenLoginAfterExpired);

                                                        IRestResponse responseDebitAfterExpiration = clientDebitAfterExpiration.Execute(requestDebitAfterExpiration);
                                                        if (responseDebitAfterExpiration.ResponseStatus.ToString() == "Completed")
                                                        {
                                                            conn.Open();
                                                            SqlCommand cmd243 = conn.CreateCommand();
                                                            cmd243.CommandText = "insert into paiements_tmoney values ('testvalide','testvalide','testvalide',GETUTCDATE()) ";
                                                            cmd243.CommandType = System.Data.CommandType.Text;
                                                            cmd243.ExecuteNonQuery();
                                                            conn.Close();

                                                            var response2 = JsonConvert.DeserializeObject<TmoneyResponse>(responseDebitAfterExpiration.Content.ToString());

                                                            // Access the data
                                                            if (response2.Data.Count > 0)
                                                            {
                                                                var transaction = response2.Data[0];
                                                                string reftmoneyAfterExpiration = transaction.RefTmoney;
                                                                string dateHeureTmoney = transaction.DateHeureTmoney;
                                                                string idRequete = transaction.IdRequete;
                                                                string statutRequete = transaction.StatutRequete;
                                                                string typeRequete = transaction.TypeRequete;
                                                                string dateHeureRequete = transaction.DateHeureRequete;
                                                                string refCommande = transaction.RefCommande;
                                                                string montant1 = transaction.Montant.ToString();
                                                                string numeroClient = transaction.NumeroClient;
                                                                string idPartenaire = transaction.IdPartenaire;
                                                                string nomPartenaire = transaction.NomPartenaire;

                                                                string messageid = "";

                                                                SqlConnection con = new SqlConnection(connString);

                                                                con.Open();
                                                                SqlTransaction transaction1;
                                                                transaction1 = con.BeginTransaction("SampleTransaction");
                                                                SqlCommand cmd300 = con.CreateCommand();
                                                                cmd300.Connection = con;
                                                                cmd300.Transaction = transaction1;
                                                                try
                                                                {
                                                                    cmd300.CommandText = "update paiementussd set refTmoney='" + refTmoney + "',statutRequete='" + statutRequete + "', typeRequete='" + typeRequete + "', codeReturn='2002', messageReturn='TRANSACTION COMPLETED', idPartenaire='" + idPartenaire + "', nomPartenaire='" + nomPartenaire + "',dateHeureTmoney='" + dateHeureTmoney + "' where idRequete='" + payment_ID_final + "'";
                                                                    cmd300.ExecuteNonQuery();

                                                                    if (statutRequete == "SUCCES")
                                                                    {
                                                                        cmd300.CommandText = "insert into paiements_tmoney values ('" + payment_ID_final + "','vtn_call_verif_2002','vtn_call_verif_2002',GETUTCDATE()) ";
                                                                        cmd300.ExecuteNonQuery();

                                                                        cmd300.CommandText = "insert into Vente_Ticket values (getutcdate(),'" + agent_id + "','" + user_id + "','" + type_ligne + "','2','" + nombre + "','" + course_id + "', '" + mission_kiosque_detail_id + "','" + montant_verif.ToString() + "','" + mode_paiement + "','" + payment_ID_final + "') ";
                                                                        cmd300.ExecuteNonQuery();

                                                                        cmd300.CommandText = " update paiementmobilevtn set ref_operation='" + refTmoney + "', vente_ticket_id=(select top 1 id from vente_ticket where user_id_vendeur='" + agent_id + "' and client_puce_id='" + user_id + "' and type_ligne_id='" + type_ligne + "' and type_ticket_id='2' and nombre='" + nombre + "' order by dateheure_vente desc) where info_json='" + payment_ID_final + "'";
                                                                        cmd300.ExecuteNonQuery();

                                                                        int j = int.Parse(nombre);
                                                                        for (int i = 1; i <= j; i++)
                                                                        {
                                                                            cmd300.CommandText += " insert into ticket values ((select top 1 id from vente_ticket where user_id_vendeur='" + agent_id + "' and client_puce_id='" + user_id + "' and type_ligne_id='" + type_ligne + "' and type_ticket_id='2' and nombre='" + nombre + "' order by dateheure_vente desc),'','','" + user_id + "',getutcdate())";
                                                                        }
                                                                        cmd300.ExecuteNonQuery();
                                                                    }

                                                                    transaction1.Commit();
                                                                    //Console.WriteLine("Both records are written to database.");
                                                                }
                                                                catch (Exception ex)
                                                                {
                                                                    //Console.WriteLine("Commit Exception Type: {0}", ex.GetType());
                                                                    //Console.WriteLine("  Message: {0}", ex.Message);
                                                                    try
                                                                    {
                                                                        transaction1.Rollback();
                                                                    }
                                                                    catch (Exception ex2)
                                                                    {
                                                                        Console.WriteLine("Rollback Exception Type: {0}", ex2.GetType());
                                                                        Console.WriteLine("  Message: {0}", ex2.Message);
                                                                    }
                                                                }
                                                                con.Close();

                                                                //if (statutRequete == "SUCCES")
                                                                //{

                                                                //    messageid = "";
                                                                //    string status = "";

                                                                //    string contenusms = "Votre achat de " + nombre + " ticket(s) " + libelle_typeticket + " a été effectué avec succès.La SOTRAL vous remercie pour votre confiance.";
                                                                //    var guidpayment = Guid.NewGuid().ToString();
                                                                //    string payment_ID = guidpayment.Replace("-", "").Substring(1, 10);
                                                                //    string ApiSMSLink = ConfigurationManager.AppSettings["ApiSMSLink"];
                                                                //    string APIKey = ConfigurationManager.AppSettings["APIKey"];
                                                                //    string APISecret = ConfigurationManager.AppSettings["APISecret"];
                                                                //    ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

                                                                //    var client = new RestClient(ApiSMSLink);
                                                                //    var request = new RestRequest(Method.POST);
                                                                //    request.Timeout = -1;
                                                                //    request.AddHeader("Content-Type", "application/json");
                                                                //    request.AddParameter("application/json", "{\"from\":\"SOTRAL\",\"to\":\"" + MSISDN + "\" ,\"text\":\"" + contenusms + "\",\"reference\":\"" + payment_ID + "\",\"api_key\":\"" + APIKey + "\",\"api_secret\":\"" + APISecret + "\"}", ParameterType.RequestBody);

                                                                //    IRestResponse response1 = client.Execute(request);
                                                                //    if (response1.ResponseStatus.ToString() == "Completed")
                                                                //    {

                                                                //        test = response1.Content;
                                                                //        SimpleJson.DeserializeObject(test);
                                                                //        MyInfo_SMS elements = JsonConvert.DeserializeObject<MyInfo_SMS>(test);
                                                                //        messageid = elements.messageid;
                                                                //        status = elements.status;


                                                                //        con.Open();
                                                                //        SqlTransaction transaction2;
                                                                //        transaction2 = con.BeginTransaction("SampleTransaction");
                                                                //        cmd.Connection = con;
                                                                //        cmd.Transaction = transaction2;
                                                                //        try
                                                                //        {

                                                                //            if (status == "200")
                                                                //            {
                                                                //                cmd.CommandText = "insert into listesms values ('SOTRAL','1','" + MSISDN + "','Succès','" + contenusms + "','" + messageid + "',getdate(),'99') ";
                                                                //                cmd.ExecuteNonQuery();
                                                                //            }
                                                                //            else
                                                                //            {
                                                                //                cmd.CommandText = "insert into listesms values ('SOTRAL','1','" + MSISDN + "','Echec','" + contenusms + "','" + messageid + "',getdate(),'99') ";
                                                                //                cmd.ExecuteNonQuery();
                                                                //            }
                                                                //            //Console.WriteLine("Both records are written to database.");
                                                                //            transaction2.Commit();

                                                                //        }
                                                                //        catch (Exception ex)
                                                                //        {
                                                                //            //Console.WriteLine("Commit Exception Type: {0}", ex.GetType());
                                                                //            //Console.WriteLine("  Message: {0}", ex.Message);
                                                                //            try
                                                                //            {
                                                                //                transaction2.Rollback();
                                                                //            }
                                                                //            catch (Exception ex2)
                                                                //            {
                                                                //                Console.WriteLine("Rollback Exception Type: {0}", ex2.GetType());
                                                                //                Console.WriteLine("  Message: {0}", ex2.Message);
                                                                //            }
                                                                //        }
                                                                //        con.Close();
                                                                //    }
                                                                //}


                                                            }

                                                            conn.Open();
                                                            SqlCommand cmd2434 = conn.CreateCommand();
                                                            cmd2434.CommandText = "insert into paiements_tmoney values ('" + response2.Total.ToString() + "','" + response2.Data.Count.ToString() + "','test',GETUTCDATE()) ";
                                                            cmd2434.CommandType = System.Data.CommandType.Text;
                                                            cmd2434.ExecuteNonQuery();
                                                            conn.Close();

                                                        }
                                                    }
                                                }
                                                else
                                                {
                                                    var response3 = JsonConvert.DeserializeObject<TmoneyResponse>(responseDebit.Content.ToString());

                                                    // Access the data
                                                    if (response3.Data.Count > 0)
                                                    {
                                                        var transaction = response3.Data[0];
                                                        string reftmoneyAfterExpiration = transaction.RefTmoney;
                                                        string dateHeureTmoney = transaction.DateHeureTmoney;
                                                        string idRequete = transaction.IdRequete;
                                                        string statutRequete = transaction.StatutRequete;
                                                        string typeRequete = transaction.TypeRequete;
                                                        string dateHeureRequete = transaction.DateHeureRequete;
                                                        string refCommande = transaction.RefCommande;
                                                        string montant1 = transaction.Montant.ToString();
                                                        string numeroClient = transaction.NumeroClient;
                                                        string idPartenaire = transaction.IdPartenaire;
                                                        string nomPartenaire = transaction.NomPartenaire;

                                                        string messageid = "";

                                                        SqlConnection con = new SqlConnection(connString);

                                                        con.Open();
                                                        SqlTransaction transaction1;
                                                        transaction1 = con.BeginTransaction("SampleTransaction");
                                                        SqlCommand cmd400 = con.CreateCommand();
                                                        cmd400.Connection = con;
                                                        cmd400.Transaction = transaction1;
                                                        try
                                                        {
                                                            cmd400.CommandText = "update paiementussd set refTmoney='" + refTmoney + "',statutRequete='" + statutRequete + "', typeRequete='" + typeRequete + "', codeReturn='2002', messageReturn='TRANSACTION COMPLETED', idPartenaire='" + idPartenaire + "', nomPartenaire='" + nomPartenaire + "',dateHeureTmoney='" + dateHeureTmoney + "' where idRequete='" + payment_ID_final + "'";
                                                            cmd400.ExecuteNonQuery();

                                                            if (statutRequete == "SUCCES")
                                                            {
                                                                cmd400.CommandText = "insert into paiements_tmoney values ('" + payment_ID_final + "','vtn_call_verif_2002','vtn_call_verif_2002',GETUTCDATE()) ";
                                                                cmd400.ExecuteNonQuery();

                                                                cmd400.CommandText = "insert into Vente_Ticket values (getutcdate(),'" + agent_id + "','" + user_id + "','" + type_ligne + "','2','" + nombre + "','" + course_id + "', '" + mission_kiosque_detail_id + "','" + montant_verif.ToString() + "','" + mode_paiement + "','" + payment_ID_final + "') ";
                                                                cmd400.ExecuteNonQuery();

                                                                cmd400.CommandText = " update paiementmobilevtn set ref_operation='" + refTmoney + "', vente_ticket_id=(select top 1 id from vente_ticket where user_id_vendeur='" + agent_id + "' and client_puce_id='" + user_id + "' and type_ligne_id='" + type_ligne + "' and type_ticket_id='2' and nombre='" + nombre + "' order by dateheure_vente desc) where info_json='" + payment_ID_final + "'";
                                                                cmd400.ExecuteNonQuery();

                                                                int j = int.Parse(nombre);
                                                                for (int i = 1; i <= j; i++)
                                                                {
                                                                    cmd400.CommandText += " insert into ticket values ((select top 1 id from vente_ticket where user_id_vendeur='" + agent_id + "' and client_puce_id='" + user_id + "' and type_ligne_id='" + type_ligne + "' and type_ticket_id='2' and nombre='" + nombre + "' order by dateheure_vente desc),'','','" + user_id + "',getutcdate())";
                                                                }
                                                                cmd400.ExecuteNonQuery();
                                                            }

                                                            transaction1.Commit();
                                                            //Console.WriteLine("Both records are written to database.");
                                                        }
                                                        catch (Exception ex)
                                                        {
                                                            //Console.WriteLine("Commit Exception Type: {0}", ex.GetType());
                                                            //Console.WriteLine("  Message: {0}", ex.Message);
                                                            try
                                                            {
                                                                transaction1.Rollback();
                                                            }
                                                            catch (Exception ex2)
                                                            {
                                                                Console.WriteLine("Rollback Exception Type: {0}", ex2.GetType());
                                                                Console.WriteLine("  Message: {0}", ex2.Message);
                                                            }
                                                        }
                                                        con.Close();

                                                        //if (statutRequete == "SUCCES")
                                                        //{

                                                        //    messageid = "";
                                                        //    string status = "";

                                                        //    string contenusms = "Votre achat de " + nombre + " ticket(s) " + libelle_typeticket + " a été effectué avec succès.La SOTRAL vous remercie pour votre confiance.";
                                                        //    var guidpayment = Guid.NewGuid().ToString();
                                                        //    string payment_ID = guidpayment.Replace("-", "").Substring(1, 10);
                                                        //    string ApiSMSLink = ConfigurationManager.AppSettings["ApiSMSLink"];
                                                        //    string APIKey = ConfigurationManager.AppSettings["APIKey"];
                                                        //    string APISecret = ConfigurationManager.AppSettings["APISecret"];
                                                        //    ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

                                                        //    var client = new RestClient(ApiSMSLink);
                                                        //    var request = new RestRequest(Method.POST);
                                                        //    request.Timeout = -1;
                                                        //    request.AddHeader("Content-Type", "application/json");
                                                        //    request.AddParameter("application/json", "{\"from\":\"SOTRAL\",\"to\":\"" + MSISDN + "\" ,\"text\":\"" + contenusms + "\",\"reference\":\"" + payment_ID + "\",\"api_key\":\"" + APIKey + "\",\"api_secret\":\"" + APISecret + "\"}", ParameterType.RequestBody);

                                                        //    IRestResponse response1 = client.Execute(request);
                                                        //    if (response1.ResponseStatus.ToString() == "Completed")
                                                        //    {

                                                        //        test = response1.Content;
                                                        //        SimpleJson.DeserializeObject(test);
                                                        //        MyInfo_SMS elements = JsonConvert.DeserializeObject<MyInfo_SMS>(test);
                                                        //        messageid = elements.messageid;
                                                        //        status = elements.status;


                                                        //        con.Open();
                                                        //        SqlTransaction transaction2;
                                                        //        transaction2 = con.BeginTransaction("SampleTransaction");
                                                        //        cmd.Connection = con;
                                                        //        cmd.Transaction = transaction2;
                                                        //        try
                                                        //        {

                                                        //            if (status == "200")
                                                        //            {
                                                        //                cmd.CommandText = "insert into listesms values ('SOTRAL','1','" + MSISDN + "','Succès','" + contenusms + "','" + messageid + "',getdate(),'99') ";
                                                        //                cmd.ExecuteNonQuery();
                                                        //            }
                                                        //            else
                                                        //            {
                                                        //                cmd.CommandText = "insert into listesms values ('SOTRAL','1','" + MSISDN + "','Echec','" + contenusms + "','" + messageid + "',getdate(),'99') ";
                                                        //                cmd.ExecuteNonQuery();
                                                        //            }
                                                        //            //Console.WriteLine("Both records are written to database.");
                                                        //            transaction2.Commit();

                                                        //        }
                                                        //        catch (Exception ex)
                                                        //        {
                                                        //            //Console.WriteLine("Commit Exception Type: {0}", ex.GetType());
                                                        //            //Console.WriteLine("  Message: {0}", ex.Message);
                                                        //            try
                                                        //            {
                                                        //                transaction2.Rollback();
                                                        //            }
                                                        //            catch (Exception ex2)
                                                        //            {
                                                        //                Console.WriteLine("Rollback Exception Type: {0}", ex2.GetType());
                                                        //                Console.WriteLine("  Message: {0}", ex2.Message);
                                                        //            }
                                                        //        }
                                                        //        con.Close();
                                                        //    }
                                                        //}
                                                    }
                                                    else
                                                    {
                                                        result[0] = refTmoney;
                                                    }

                                                }
                                            }
                                        }
                                        catch (Exception e)
                                        {
                                            result[1] = e.ToString();
                                        }
                                    }


                                });
                            task2.Start();
                        }
                            else
                            {
                                mode_paiement = "FLOOZ";
                                request.AddParameter("application/json", "{\"auth_token\":\"" + ClientToken + "\",\"network\":\"FLOOZ\" ,\"phone_number\":\"" + num_client_payeur + "\",\"amount\":\"" + used_price * int.Parse(nombre) + "\",\"description\":\"vente ticket imprime\",\"identifier\":\"" + payment_ID + "\"}", ParameterType.RequestBody);
                            }

                            //IRestResponse response = clientNew.Execute(request);
                            //if (response.ResponseStatus.ToString() == "Completed")
                            //{

                            //    string test = response.Content;
                            //    SimpleJson.DeserializeObject(test);
                            //    MyInfo routes_list = JsonConvert.DeserializeObject<MyInfo>(test);
                            //    tx_reference = routes_list.tx_reference;
                            //    status = routes_list.status;
                            //    PaymentIDList.Add(new PaymentID { payment_ID = payment_ID });

                            //    conn.Open();
                            //    SqlCommand cmd = conn.CreateCommand();
                            //    SqlTransaction transaction;
                            //    transaction = conn.BeginTransaction("SampleTransaction");
                            //    cmd.Connection = conn;
                            //    cmd.Transaction = transaction;
                            //    try
                            //    {
                            //        cmd.CommandText = "insert into Vente_Ticket values (getutcdate(),'" + agent_id + "','" + user_id + "','" + type_ligne + "','2','" + nombre + "','" + course_id + "', '" + mission_kiosque_detail_id + "','" + montant.ToString() + "','" + mode_paiement + "','" + payment_ID + "') ";
                            //        cmd.ExecuteNonQuery();

                            //        cmd.CommandText = "insert into paiementmobilevtn values ('" + payment_ID + "','" + tx_reference + "',getutcdate(),'" + num_client_payeur + "','" + used_price * int.Parse(nombre) + "','" + agent_id + "','" + user_id + "','" + type_ligne + "','" + nombre + "','" + course_id + "', '" + mission_kiosque_detail_id + "','') ";
                            //        cmd.ExecuteNonQuery();

                            //        transaction.Commit();
                            //        //Console.WriteLine("Both records are written to database.");
                            //        result[0] = "OK";

                            //    }
                            //    catch (Exception ex)
                            //    {
                            //        //Console.WriteLine("Commit Exception Type: {0}", ex.GetType());
                            //        //Console.WriteLine("  Message: {0}", ex.Message);
                            //        try
                            //        {
                            //            transaction.Rollback();
                            //        }
                            //        catch (Exception ex2)
                            //        {
                            //            Console.WriteLine("Rollback Exception Type: {0}", ex2.GetType());
                            //            Console.WriteLine("  Message: {0}", ex2.Message);
                            //        }
                            //    }
                            //    conn.Close();
                            //}
                        }
                    
                    catch (Exception e)
                    { //return e.ToString(); 
                    }
                    return new JsonResult()
                    {
                        Data = PaymentIDList,
                        JsonRequestBehavior = JsonRequestBehavior.AllowGet
                    };
                }
                else
                {
                    if (user_id != "")
                    {
                        try
                        {
                            //using (SqlConnection conn = new SqlConnection(connString))
                            {
                                conn.Open();
                                SqlCommand cmd = conn.CreateCommand();
                                SqlTransaction transaction;
                                transaction = conn.BeginTransaction("SampleTransaction");
                                cmd.Connection = conn;
                                cmd.Transaction = transaction;
                                try
                                {
                                    cmd.CommandText = "insert into Vente_Ticket values (getutcdate(),'" + agent_id + "','" + user_id + "','" + type_ligne + "','2','" + nombre + "','" + course_id + "', '" + mission_kiosque_detail_id + "','" + montant.ToString() + "','" + mode_paiement + "','" + payment_ID + "') ";
                                    cmd.ExecuteNonQuery();

                                    cmd.CommandText = "";
                                    int j = int.Parse(nombre);
                                    for (int i = 1; i <= j; i++)
                                    {
                                        cmd.CommandText += " insert into ticket values ((select top 1 id from vente_ticket where user_id_vendeur='" + agent_id + "' and client_puce_id='" + user_id + "' and type_ligne_id='" + type_ligne + "' and type_ticket_id='2' and nombre='" + nombre + "' order by dateheure_vente desc),'','','" + user_id + "',getutcdate())";
                                    } 
                                    cmd.ExecuteNonQuery();

                                    transaction.Commit();
                                    StatusList.Add(new Status { StatusCode = "200", StatusMessage = "Vente effectuee avec succes" });

                                }
                                catch (Exception ex)
                                {
                                    //Console.WriteLine("Commit Exception Type: {0}", ex.GetType());
                                    //Console.WriteLine("  Message: {0}", ex.Message);
                                    try
                                    {
                                        transaction.Rollback();
                                    }
                                    catch (Exception ex2)
                                    {
                                        Console.WriteLine("Rollback Exception Type: {0}", ex2.GetType());
                                        Console.WriteLine("  Message: {0}", ex2.Message);
                                    }
                                }
                                conn.Close();
                            }
                        }
                        catch (Exception ex)
                        {
                            result[0] = "Erreur rencontrée lors de la lecture des données";
                            result[1] = ex.ToString();
                        }
                    }
                    else
                    {
                        StatusList.Add(new Status { StatusCode = "400", StatusMessage = "Vente effectuee avec erreur " });
                    }

                    return new JsonResult()
                    {
                        Data = StatusList,
                        JsonRequestBehavior = JsonRequestBehavior.AllowGet
                    };
                }
            }
        }

        // PUT api/<controller>/5
        public void Put(int id, [FromBody]string value)
        {
        }

        // DELETE api/<controller>/5
        public void Delete(int id)
        {
        }
    }
}