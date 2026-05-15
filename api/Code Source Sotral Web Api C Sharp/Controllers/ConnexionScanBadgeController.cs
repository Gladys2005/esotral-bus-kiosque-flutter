using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Web.Http;
using System.Web.Mvc;

namespace SotralWebApi.Controllers
{
    public class ConnexionScanBadgeController : ApiController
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

        public class Status
        {
            public string StatusCode { get; set; }
            public string StatusMessage { get; set; }
        }

        public class UserInfo
        {
            public string id { get; set; }
            public string id_sotral { get; set; }
            public string nom { get; set; }
            public string prenoms { get; set; }
            public string login { get; set; }
            public string type { get; set; }
            public string puce { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string tag_id, string num_douchette, [FromBody]string value)
        {
            string[] result = new string[3];
            var StatusList = new List<Status>();
            var UserInfo = new List<UserInfo>();
            string numero_puce = "";

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
            SqlConnection conn0 = new SqlConnection(connString);
            conn0.Open();
            SqlCommand cmd0 = conn0.CreateCommand();
            cmd0.CommandText = "select numero_puce from Puces_NFC where tag_id_puce='" + tag_id + "' ";
            cmd0.CommandType = System.Data.CommandType.Text;
            cmd0.CommandTimeout = 0;
            SqlDataReader rd0 = cmd0.ExecuteReader();

            while (rd0.Read())
            {
                numero_puce = rd0["numero_puce"].ToString().Trim();     
            
            }
            conn0.Close();

            if (numero_puce != "")
            {

                try
                {
                    using (SqlConnection conn = new SqlConnection(connString))
                    {
                        conn.Open();
                        SqlCommand cmd = conn.CreateCommand();
                        cmd.CommandText = "SELECT id ,id_sotral,nom,prenoms,login,type_user_id,puce FROM users where puce='" + numero_puce + "'ORDER BY id ASC";
                        cmd.CommandType = System.Data.CommandType.Text;
                        cmd.CommandTimeout = 0;
                        SqlDataReader rd = cmd.ExecuteReader();
                        if (!rd.HasRows)
                        {
                            //StatusList.Add(new Status { StatusCode = "300", StatusMessage = "Informations incorrectes" });
                        }
                        else
                        {

                            while (rd.Read())
                            {
                                UserInfo.Add(new UserInfo { id = rd["id"].ToString().Trim(), id_sotral = rd["id_sotral"].ToString().Trim(), nom = rd["nom"].ToString().Trim(), prenoms = rd["prenoms"].ToString().Trim(), login = rd["login"].ToString().Trim(), type = rd["type_user_id"].ToString().Trim(), puce = rd["puce"].ToString().Trim() });
                            }

                        }
                        conn.Close();


                        conn.Open();
                        SqlTransaction transaction;
                        transaction = conn.BeginTransaction("SampleTransaction");
                        cmd.Connection = conn;
                        cmd.Transaction = transaction;
                        try
                        {
                            if (UserInfo[0].id != "")
                            {
                                cmd.CommandText = "UPDATE connexions set hour_signout=getutcdate() where user_id='" + UserInfo[0].id + "' ";
                                cmd.ExecuteNonQuery();

                                cmd.CommandText = "INSERT into connexions values (" + UserInfo[0].id + "," + num_douchette + ",'',getutcdate(),getutcdate())";
                                cmd.ExecuteNonQuery();

                                transaction.Commit();
                            }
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
                catch (Exception ex)
                {
                    result[0] = "Erreur rencontrée lors de la lecture des données";
                    result[1] = ex.ToString();
                }

                return new JsonResult()
                {
                    Data = UserInfo,
                    JsonRequestBehavior = JsonRequestBehavior.AllowGet
                };
            }
            else
            {
                return new JsonResult()
                {
                    Data = false,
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