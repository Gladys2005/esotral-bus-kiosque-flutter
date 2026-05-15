using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Text;
using System.Web.Http;
using System.Web.Mvc;

namespace SotralWebApi.Controllers
{
    public class GetDouchetteController : ApiController
    {
        // GET api/<controller>
        public JsonResult Get(string num_douchette)
        {
            return Post(num_douchette, null);
        }

        // GET api/<controller>/5
        public string Get(int id)
        {
            return "value";
        }

        public class DouchetteList
        {
            public string id { get; set; }
            public string centre_type { get; set; }
            public string centre_id { get; set; }
            public string mac_imprimante { get; set; }
            public string mac_douchette { get; set; }
            public string num_serie { get; set; }
            public string num_douchette { get; set; }
            public string created_at { get; set; }
            public string updated_at { get; set; }
        }


        // POST api/<controller>
        public JsonResult Post(string num_douchette, [FromBody]string value)
        {
            string[] result = new string[3];
            var DouchetteList = new List<DouchetteList>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "SELECT id ,centre_type,centre_id,mac_imprimante,mac_douchette,num_serie,num_douchette,created_at,updated_at FROM douchettes where num_douchette='" + num_douchette + "' ORDER BY id ASC";
                    cmd.CommandType = System.Data.CommandType.Text;
                    cmd.CommandTimeout = 0;
                    SqlDataReader rd = cmd.ExecuteReader();
                    if (!rd.HasRows)
                    {
                    }
                    else
                    {
                        while (rd.Read())
                        {
                            DouchetteList.Add(new DouchetteList { id = rd["id"].ToString().Trim(), centre_type = rd["centre_type"].ToString().Trim(), centre_id = rd["centre_id"].ToString().Trim(), mac_imprimante = rd["mac_imprimante"].ToString().Trim(), mac_douchette = rd["mac_douchette"].ToString().Trim(), num_serie = rd["num_serie"].ToString().Trim(), num_douchette = rd["num_douchette"].ToString().Trim(), created_at = rd["created_at"].ToString().Trim(), updated_at = rd["updated_at"].ToString().Trim() });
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
                Data = DouchetteList,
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