using RestSharp;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Web.Http;

namespace SotralWebApi.Controllers
{
    public class CallBackController : ApiController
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
        public struct MyResult
        {
            public string tx_reference { get; set; }
            public string identifier { get; set; }
            public string payment_reference { get; set; }
            public string amount { get; set; }
            public string datetime { get; set; }
            public string payment_method { get; set; }
            public string phone_number { get; set; }


        }

        [HttpPost]
        public string Post(MyResult result)
        {

            string nombre="";
            string agent_id= "";
            string user_id = "";
            string type_ligne = "";
            string course_id = "";
            string montant = "";
            string litige_id = "";
            string passager_id = "";
            string a_retourner = "";
            string restant = "";
            string phonepayeur = "";
            string APIKey = ConfigurationManager.AppSettings["APIKey"];
            string APISecret = ConfigurationManager.AppSettings["APISecret"];
            string ApiSMSLink = ConfigurationManager.AppSettings["ApiSMSLink"];


            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
            if (result.identifier.Substring(0, 3) == "vti")
            {
                SqlConnection conn1 = new SqlConnection(connString);
                conn1.Open();
                SqlCommand cmd1 = conn1.CreateCommand();
                cmd1.CommandText = "select nombre, agent_id, user_id, type_ligne,course_id from paiementmobilevti where info_json='" + result.identifier + "'";
                cmd1.CommandType = System.Data.CommandType.Text;
                cmd1.CommandTimeout = 0;
                SqlDataReader rd1 = cmd1.ExecuteReader();
                if (!rd1.HasRows)
                {
                }
                else
                {
                    while (rd1.Read())
                    {
                        nombre = rd1["nombre"].ToString().Trim();
                        agent_id = rd1["agent_id"].ToString().Trim();
                        user_id = rd1["user_id"].ToString().Trim();
                        type_ligne = rd1["type_ligne"].ToString().Trim();
                    }
                }
                conn1.Close();

                try
                {
                    using (SqlConnection con = new SqlConnection(connString))
                    {
                        using (SqlCommand cmd = new SqlCommand())
                        {
                            con.Open();
                            SqlTransaction transaction;
                            transaction = con.BeginTransaction("SampleTransaction");
                            cmd.Connection = con;
                            cmd.Transaction = transaction;
                            try
                            {
                                int j = int.Parse(nombre);
                                for (int i = 1; i <= j; i++)
                                {
                                    var code_qr = Guid.NewGuid().ToString();
                                    cmd.CommandText += " insert into ticket values ((select top 1 id from vente_ticket where user_id_vendeur='" + agent_id + "' and client_puce_id='" + user_id + "' and type_ligne_id='" + type_ligne + "' and type_ticket_id='1' and nombre='" + nombre + "' order by dateheure_vente desc),'','" + code_qr + "','" + user_id + "',getutcdate())";
                                    //CodeQrList.Add(new CodeQrList { value = code_qr });
                                }
                                cmd.ExecuteNonQuery();
                                transaction.Commit();
                                //Console.WriteLine("Both records are written to database.");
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
                            con.Close();
                        }

                    }
                }
                catch (Exception e)
                { return e.ToString(); }

                try
                {
                    using (SqlConnection con = new SqlConnection(connString))
                    {
                        using (SqlCommand cmd = new SqlCommand())
                        {
                            con.Open();
                            SqlTransaction transaction;
                            transaction = con.BeginTransaction("SampleTransaction");
                            cmd.Connection = con;
                            cmd.Transaction = transaction;
                            try
                            {
                                int j = int.Parse(nombre);
                                for (int i = 1; i <= j; i++)
                                {
                                    var code_qr = Guid.NewGuid().ToString();
                                    cmd.CommandText += " update paiementmobilevti set vente_ticket_id=(select top 1 id from vente_ticket where user_id_vendeur='" + agent_id + "' and client_puce_id='" + user_id + "' and type_ligne_id='" + type_ligne + "' and type_ticket_id='1' and nombre='" + nombre + "' order by dateheure_vente desc) where info_json='" + result.identifier + "'";
                                    //CodeQrList.Add(new CodeQrList { value = code_qr });
                                }
                                cmd.ExecuteNonQuery();
                                transaction.Commit();
                                //Console.WriteLine("Both records are written to database.");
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
                            con.Close();

                            ServicePointManager.Expect100Continue = true;
                            ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls
                                   | SecurityProtocolType.Tls11
                                   | SecurityProtocolType.Tls12
                                   | SecurityProtocolType.Ssl3;
                            var contenusms = "Félicitations pour votre achat !!! Vous venez de payer pour " + nombre + " ticket(s) imprimés. SOTRAL vous remercie pour votre confiance. Bon trajet à vous ";
                            var client = new RestClient(ApiSMSLink);
                            var request = new RestRequest(Method.POST);
                            request.Timeout = -1;
                            request.AddHeader("Content-Type", "application/json");
                            request.AddParameter("application/json", "{\"from\":\"SOTRAL\",\"to\":\"" + result.phone_number + "\" ,\"text\":\"" + contenusms + "\",\"reference\":\"" + result.identifier + "\",\"api_key\":\"" + APIKey + "\",\"api_secret\":\"" + APISecret + "\"}", ParameterType.RequestBody);
                            IRestResponse response = client.Execute(request);
                            if (response.ResponseStatus.ToString() == "Completed")
                            {
                                string test = response.Content;
                                SimpleJson.DeserializeObject(test);
                            }
                        }
                    }
                }
                catch (Exception e)
                { return e.ToString(); }
            }

           if (result.identifier.Substring(0, 3) == "vtn")
            {
                SqlConnection conn3 = new SqlConnection(connString);
                conn3.Open();
                SqlCommand cmd3 = conn3.CreateCommand();
                cmd3.CommandText = "select nombre, agent_id,phonepayeur, user_id, type_ligne,course_id from paiementmobilevtn where info_json='" + result.identifier + "'";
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
                    }
                }
                conn3.Close();

                try
                {
                    using (SqlConnection con = new SqlConnection(connString))
                    {
                        using (SqlCommand cmd = new SqlCommand())
                        {
                            con.Open();
                            SqlTransaction transaction;
                            transaction = con.BeginTransaction("SampleTransaction");
                            cmd.Connection = con;
                            cmd.Transaction = transaction;
                            try
                            {
                                int j = int.Parse(nombre);
                                for (int i = 1; i <= j; i++)
                                {
                                    cmd.CommandText += " insert into ticket values ((select top 1 id from vente_ticket where user_id_vendeur='" + agent_id + "' and client_puce_id='" + user_id + "' and type_ligne_id='" + type_ligne + "' and type_ticket_id='2' and nombre='" + nombre + "' order by dateheure_vente desc),'','','" + user_id + "',getutcdate())";
                                }
                                cmd.ExecuteNonQuery();
                                transaction.Commit();
                                //Console.WriteLine("Both records are written to database.");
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
                            con.Close();
                        }
                    }
                }
                catch (Exception e)
                { return e.ToString(); }

                try
                {
                    using (SqlConnection con = new SqlConnection(connString))
                    {
                        using (SqlCommand cmd = new SqlCommand())
                        {
                            con.Open();
                            SqlTransaction transaction;
                            transaction = con.BeginTransaction("SampleTransaction");
                            cmd.Connection = con;
                            cmd.Transaction = transaction;
                            try
                            {
                                cmd.CommandText = " update paiementmobilevtn set vente_ticket_id=(select top 1 id from vente_ticket where user_id_vendeur='" + agent_id + "' and client_puce_id='" + user_id + "' and type_ligne_id='" + type_ligne + "' and type_ticket_id='2' and nombre='" + nombre + "' order by dateheure_vente desc) where info_json='" + result.identifier + "'";
                                cmd.ExecuteNonQuery();
                                transaction.Commit();
                                //Console.WriteLine("Both records are written to database.");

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
                            con.Close();
                        }

                        ServicePointManager.Expect100Continue = true;
                        ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls
                               | SecurityProtocolType.Tls11
                               | SecurityProtocolType.Tls12
                               | SecurityProtocolType.Ssl3;
                        var contenusms = "Félicitations pour votre achat !!! Vous venez de payer pour " + nombre + " ticket(s) numériques. SOTRAL vous remercie pour votre confiance. Bon trajet à vous ";
                        var client = new RestClient(ApiSMSLink);
                        var request = new RestRequest(Method.POST);
                        request.Timeout = -1;
                        request.AddHeader("Content-Type", "application/json");
                        request.AddParameter("application/json", "{\"from\":\"SOTRAL\",\"to\":\"" + result.phone_number + "\" ,\"text\":\"" + contenusms + "\",\"reference\":\"" + result.identifier + "\",\"api_key\":\"" + APIKey + "\",\"api_secret\":\"" + APISecret + "\"}", ParameterType.RequestBody);
                        IRestResponse response = client.Execute(request);
                        if (response.ResponseStatus.ToString() == "Completed")
                        {
                            string test = response.Content;
                            SimpleJson.DeserializeObject(test);
                        }
                    }
                }
                catch (Exception e)
                { return e.ToString(); }
            
            
            }


           if (result.identifier.Substring(0, 3) == "lit")
           {
               SqlConnection conn3 = new SqlConnection(connString);
               conn3.Open();
               SqlCommand cmd3 = conn3.CreateCommand();
               cmd3.CommandText = "select litige_id, passager_id, restant, montant,a_retourner from paiementmobilelit where info_json='" + result.identifier + "'";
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
                       litige_id = rd3["litige_id"].ToString().Trim();
                       passager_id = rd3["passager_id"].ToString().Trim();
                       restant = rd3["restant"].ToString().Trim();
                       montant = rd3["montant"].ToString().Trim();
                       a_retourner = rd3["a_retourner"].ToString().Trim();
                   }
               }
               conn3.Close();

               try
               {
                   using (SqlConnection con = new SqlConnection(connString))
                   {
                       con.Open();
                       SqlCommand cmd = con.CreateCommand();
                       SqlTransaction transaction;
                       transaction = con.BeginTransaction("SampleTransaction");
                       cmd.Connection = con;
                       cmd.Transaction = transaction;
                       try
                       {
                           cmd.CommandText = "insert into paiements values ('" + passager_id + "',getutcdate(),'" + int.Parse(montant) + "','" + a_retourner + "',getutcdate(),getutcdate()) ";
                           cmd.ExecuteNonQuery();

                           cmd.CommandText = "insert into partie_payees values ('" + litige_id + "',(select top 1 id from paiements where passager_id='" + passager_id + "' and montant='" + montant + "' and a_retourner='" + a_retourner + "' order by id desc ),'" + int.Parse(montant) + "',getutcdate(),getutcdate()) ";
                           cmd.ExecuteNonQuery();


                           cmd.CommandText = "update paiementmobilelit set heurepaiement=getutcdate()  where info_json='" + result.identifier + "' ";
                           cmd.ExecuteNonQuery();

                           cmd.CommandText = "";
                           cmd.ExecuteNonQuery();


                           transaction.Commit();
                           //Console.WriteLine("Both records are written to database.");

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
                       con.Close();

                           conn3.Open();
                           string montant_litige = ""; string numero_course = ""; string point_depart = ""; string point_arrivee = ""; string immatriculation = ""; string date_heure = "";
                           SqlCommand cmd31 = conn3.CreateCommand();
                           cmd31.CommandText = "select li.montant as montant,(CONVERT(VARCHAR, li.created_at, 103)+ ' ' + substring(CONVERT(VARCHAR, li.created_at, 108),1,5)) as date_heure, c.numero_course as numero_course, po.nom_point as point_depart, pt.nom_point as point_arrivee,b.immatriculation as immatriculation from paiementmobilelit pa inner join litiges li on pa.litige_id=li.id inner join courses c on li.course_id=c.id inner join Missions_details m on c.mission_details_id=m.id inner join Points po on c.point_id_Dep = po.id inner join Points pt on c.point_id_Arr  = pt.id inner join bus b on m.bus_id=b.id where info_json='" + result.identifier + "'";
                           cmd31.CommandType = System.Data.CommandType.Text;
                           cmd31.CommandTimeout = 0;
                           SqlDataReader rd31 = cmd31.ExecuteReader();
                           if (!rd31.HasRows)
                           {
                           }
                           else
                           {
                               while (rd31.Read())
                               {
                                   montant_litige = rd31["montant"].ToString().Trim();
                                   numero_course = rd31["numero_course"].ToString().Trim();
                                   point_depart = rd31["point_depart"].ToString().Trim();
                                   point_arrivee = rd31["point_arrivee"].ToString().Trim();
                                   immatriculation = rd31["immatriculation"].ToString().Trim();
                                   date_heure = rd31["date_heure"].ToString().Trim();
                               }
                           }
                           conn3.Close();


                           ServicePointManager.Expect100Continue = true;
                           ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls
                                  | SecurityProtocolType.Tls11
                                  | SecurityProtocolType.Tls12
                                  | SecurityProtocolType.Ssl3;
                           var contenusms = "Vous avez payé une amende de "+montant_litige+" FCFA le "+date_heure+" pour la Course n "+numero_course+", de "+point_depart+" à "+point_arrivee+" du Bus "+immatriculation+"";
                           var client = new RestClient(ApiSMSLink);
                           var request = new RestRequest(Method.POST);
                           request.Timeout = -1;
                           request.AddHeader("Content-Type", "application/json");
                           request.AddParameter("application/json", "{\"from\":\"SOTRAL\",\"to\":\"" + result.phone_number + "\" ,\"text\":\"" + contenusms + "\",\"reference\":\"" + result.identifier + "\",\"api_key\":\"" + APIKey + "\",\"api_secret\":\"" + APISecret + "\"}", ParameterType.RequestBody);
                           IRestResponse response = client.Execute(request);
                           if (response.ResponseStatus.ToString() == "Completed")
                           {
                               string test = response.Content;
                               SimpleJson.DeserializeObject(test);
                           }


                   }
               }
               catch (Exception e)
               { return e.ToString(); }

           }

            return "ok";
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