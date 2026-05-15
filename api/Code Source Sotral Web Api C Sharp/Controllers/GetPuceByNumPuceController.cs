using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.Http;
using System.Web.Mvc;

namespace SotralWebApi.Controllers
{
    public class GetPuceByNumPuceController : ApiController
    {
        public IEnumerable<string> Get()
        {
            return new string[] { "value1", "value2" };
        }

        // GET api/<controller>/5
        public string Get(int id)
        {
            return "value";
        }

        public class PuceInfo
        {
            public string id { get; set; }
            public string tag_id_puce { get; set; }
            public string numero_puce { get; set; }
            public string numero_phone { get; set; }
            public string status { get; set; }

        }

        // POST api/<controller>
        public JsonResult Post(string numero_puce_user, [FromBody]string value)
        {
            string[] result = new string[3];
            var PuceInfo = new List<PuceInfo>();
            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select id,tag_id_puce,numero_puce,numero_phone,status from Puces_NFC where numero_puce='" + numero_puce_user + "'";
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
                            PuceInfo.Add(new PuceInfo
                            {
                                id = rd["id"].ToString().Trim(),
                                tag_id_puce = rd["tag_id_puce"].ToString().Trim(),
                                numero_puce = rd["numero_puce"].ToString().Trim(),
                                numero_phone = rd["numero_phone"].ToString().Trim(),
                                status = rd["status"].ToString().Trim()
                            });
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
                Data = PuceInfo,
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