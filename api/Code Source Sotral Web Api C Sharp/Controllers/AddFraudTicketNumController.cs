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
    public class AddFraudTicketNumController : ApiController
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

        public class LitigeInfo

        {  public string id { get; set; } 
           public string course_id { get; set; } 
           public string passager_id { get; set; } 
           public string client_id { get; set; } 
           public string heure { get; set; }
           public string codeQR { get; set; }
           public string montant { get; set; }  
           public string restant { get; set; }
           public string registerer_id { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string course_id, string tag_id, string controleur_id, [FromBody]string value)
        {
            var StatusList = new List<Status>();
            var LitigeList = new List<LitigeInfo>();

            string MontantAmende="";

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            SqlConnection conn1 = new SqlConnection(connString);
                conn1.Open();
                SqlCommand cmd1 = conn1.CreateCommand();
                cmd1.CommandText = "SELECT tarif_course+(tarif_course*(taux_amende/100)) as valeur FROM Courses b join Missions_details t on b.mission_details_id=t.id join Ligne_Bus c on t.ligne_bus_id=c.id join type_ligne r on r.id=c.type_ligne_id where b.id=" + course_id + " ORDER BY b.id DESC";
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
                        MontantAmende = rd1["valeur"].ToString().Trim().Replace(".000000", "");
                    }
                }
                conn1.Close();


                conn1.Open();
                SqlCommand cmd = conn1.CreateCommand();
                SqlTransaction transaction;
                transaction = conn1.BeginTransaction("SampleTransaction");
                cmd.Connection = conn1;
                cmd.Transaction = transaction;
                try
                {
                    cmd.CommandText = "INSERT into litiges values ('" + course_id + "',(select id from users where puce=(select numero_puce from Puces_NFC where tag_id_puce='" + tag_id.Replace("%20", " ") + "' )),(select id from users where puce=(select numero_puce from Puces_NFC where tag_id_puce='" + tag_id.Replace("%20", " ") + "' )),getutcdate(),''," + int.Parse(MontantAmende) + "," + int.Parse(MontantAmende) + ",getutcdate(),getutcdate(),'" + controleur_id + "')";
                    cmd.ExecuteNonQuery();

                    StatusList.Add(new Status { StatusCode = "200", StatusMessage = "Insert done" });

                    transaction.Commit();
                    //Console.WriteLine("Both records are written to database.");

                }
                catch (Exception ex)
                {
                    //Console.WriteLine("Commit Exception Type: {0}", ex.GetType());
                    //Console.WriteLine("  Message: {0}", ex.Message);
                    try
                    {
                        StatusList.Add(new Status { StatusCode = "400", StatusMessage = ex.ToString() });

                        transaction.Rollback();
                    }
                    catch (Exception ex2)
                    {
                        Console.WriteLine("Rollback Exception Type: {0}", ex2.GetType());
                        Console.WriteLine("  Message: {0}", ex2.Message);
                    }
                }
                conn1.Close();


            try
            {
                using (SqlConnection conn2 = new SqlConnection(connString))
                {
                    conn2.Open();
                    SqlCommand cmd2 = conn2.CreateCommand();
                    cmd2.CommandText = "select id,course_id,passager_id,client_id,FORMAT(heure, 'yyyyMMddHHmmss') as heure,codeQR,montant,restant,registerer_id from litiges where course_id='" + course_id + "' and client_id=(select id from users where puce=(select numero_puce from Puces_NFC where tag_id_puce='" + tag_id.Replace("%20", " ") + "' )) and registerer_id='" + controleur_id + "' and montant='" + MontantAmende + "' and restant='" + MontantAmende + "'";
                    cmd2.CommandType = System.Data.CommandType.Text;
                    cmd2.CommandTimeout = 0;
                    cmd2.ExecuteNonQuery();
                    SqlDataReader rd2 = cmd2.ExecuteReader();
                    if (!rd2.HasRows)
                    {
                    }
                    else
                    {
                        while (rd2.Read())
                        {
                            LitigeList.Add(new LitigeInfo
                            {
                                id = rd2["id"].ToString().Trim(),
                                course_id = rd2["course_id"].ToString().Trim(),
                                passager_id = rd2["passager_id"].ToString().Trim(),
                                client_id = rd2["client_id"].ToString().Trim(),
                                heure = rd2["heure"].ToString().Trim(),
                                codeQR = rd2["codeQR"].ToString().Trim(),
                                montant = rd2["montant"].ToString().Trim(),
                                restant = rd2["restant"].ToString().Trim(),
                                registerer_id = rd2["registerer_id"].ToString().Trim()
                            });
                        }
                    }
                    conn2.Close();

                }
            }
            catch (Exception ex)
            {
                StatusList.Add(new Status { StatusCode = "400", StatusMessage = ex.ToString() });

            }

            return new JsonResult()
            {
                Data = LitigeList,
                JsonRequestBehavior = JsonRequestBehavior.AllowGet
            };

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