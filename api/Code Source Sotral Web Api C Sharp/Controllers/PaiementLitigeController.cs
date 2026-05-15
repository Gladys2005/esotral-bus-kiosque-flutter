using Newtonsoft.Json;
using RestSharp;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Web.Http;
using System.Web.Mvc;

namespace SotralWebApi.Controllers
{
    public class PaiementLitigeController : ApiController
    {
        // GET api/<controller>
        public IEnumerable<string> Get()
        {
            return new string[] { "value1", "value2" };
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


        // GET api/<controller>/5
        public string Get(int id)
        {
            return "value";
        }

        public class PaiementInfo
        {
            public string montant_restant  { get; set; }
            public string montant_a_retourner { get; set; }
        }


        // POST api/<controller>
        public JsonResult Post(string passager_id, string montant_paye, string litige_id, string num_client_payeur, [FromBody]string value)
        {
            string[] result = new string[3];
            var PaiementInfo = new List<PaiementInfo>();
            string montant = "";
            int restant = 0;
            int a_retourner = 0;
            var PaymentIDList = new List<PaymentID>();
            var guid = Guid.NewGuid().ToString();
            string payment_ID = "lit" + guid.Replace("-", "").Substring(1, 7);
            int used_price = 0;
            string tx_reference = "";
            string status = "";
            string ClientToken = ConfigurationManager.AppSettings["ClientToken"];
            string ApiLink = ConfigurationManager.AppSettings["ApiLink"];




            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
            SqlConnection conn = new SqlConnection(connString);
            conn.Open();
            SqlCommand cmd1 = conn.CreateCommand();
            cmd1.CommandText = "select montant, restant from litiges where id='" + litige_id + "'";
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
                    montant = rd1["montant"].ToString().Trim();
                    restant = int.Parse(rd1["restant"].ToString().Trim());
                }

            }

            if (int.Parse(montant_paye) > int.Parse(montant))
            { a_retourner = int.Parse(montant_paye) - int.Parse(montant);
            restant = 0;
            }
            else
            { restant = int.Parse(montant) - int.Parse(montant_paye);
            a_retourner = 0;
            }

            conn.Close();
            if (num_client_payeur == null)
            {
                conn.Open();
                SqlCommand cmd = conn.CreateCommand();
                SqlTransaction transaction;
                transaction = conn.BeginTransaction("SampleTransaction");
                cmd.Connection = conn;
                cmd.Transaction = transaction;
                try
                {
                    cmd.CommandText = "insert into paiements values ('" + passager_id + "',getutcdate(),'" + int.Parse(montant) + "','" + a_retourner + "',getutcdate(),getutcdate()) ";
                    cmd.ExecuteNonQuery();

                    cmd.CommandText = "insert into partie_payees values ('" + litige_id + "',(select id from paiements where passager_id='" + passager_id + "' and montant='" + montant + "' and a_retourner='" + a_retourner + "'),'" + int.Parse(montant) + "',getutcdate(),getutcdate()) ";
                    cmd.ExecuteNonQuery();

                    cmd.CommandText = "update litiges set restant =" + restant + "  where id='" + litige_id + "' ";
                    cmd.ExecuteNonQuery();

                    transaction.Commit();
                    PaiementInfo.Add(new PaiementInfo { montant_restant = "" + restant + "", montant_a_retourner = "" + a_retourner + "" });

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

                return new JsonResult()
                {
                    Data = PaiementInfo,
                    JsonRequestBehavior = JsonRequestBehavior.AllowGet
                };
            }
            else
            {
                try
                {
                    var clientNew = new RestClient(ApiLink);
                    var request = new RestRequest(Method.POST);
                    request.AddHeader("accept", "application/json");
                    request.AddHeader("content-type", "application/json");
                    if (num_client_payeur.Substring(0, 2) == "70" || num_client_payeur.Substring(0, 2) == "73" || num_client_payeur.Substring(0, 2) == "90" || num_client_payeur.Substring(0, 2) == "91" || num_client_payeur.Substring(0, 2) == "92" || num_client_payeur.Substring(0, 2) == "93")
                    {
                        request.AddParameter("application/json", "{\"auth_token\":\"" + ClientToken + "\",\"network\":\"TMONEY\" ,\"phone_number\":\"" + num_client_payeur + "\",\"amount\":\"" + montant_paye + "\",\"description\":\"vente ticket imprime\",\"identifier\":\"" + payment_ID + "\"}", ParameterType.RequestBody);
                    }
                    else
                    {
                        request.AddParameter("application/json", "{\"auth_token\":\"" + ClientToken + "\",\"network\":\"FLOOZ\" ,\"phone_number\":\"" + num_client_payeur + "\",\"amount\":\"" + montant_paye + "\",\"description\":\"vente ticket imprime\",\"identifier\":\"" + payment_ID + "\"}", ParameterType.RequestBody);
                    }

                    IRestResponse response = clientNew.Execute(request);
                    if (response.ResponseStatus.ToString() == "Completed")
                    {

                        string test = response.Content;
                        SimpleJson.DeserializeObject(test);
                        MyInfo routes_list = JsonConvert.DeserializeObject<MyInfo>(test);
                        tx_reference = routes_list.tx_reference;
                        status = routes_list.status;
                        PaymentIDList.Add(new PaymentID { payment_ID = payment_ID });

                        conn.Open();
                        SqlCommand cmd = conn.CreateCommand();
                        SqlTransaction transaction;
                        transaction = conn.BeginTransaction("SampleTransaction");
                        cmd.Connection = conn;
                        cmd.Transaction = transaction;
                        try
                        {
                            cmd.CommandText = "insert into paiementmobilelit values ('" + payment_ID + "','" + tx_reference + "',null,'" + num_client_payeur + "','" + montant_paye + "','" + litige_id + "','" + passager_id + "','" + a_retourner + "','" + restant + "') ";
                            cmd.ExecuteNonQuery();
                            transaction.Commit();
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
                catch (Exception e)
                { //return e.ToString(); 
                }
                return new JsonResult()
                {
                    Data = PaymentIDList,
                    JsonRequestBehavior = JsonRequestBehavior.AllowGet
                };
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