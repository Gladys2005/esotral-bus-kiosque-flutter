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
    public class GetKiosqueController : ApiController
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

        public class KiosqueInfo
        {
            public string id { get; set; }
            public string nom { get; set; }
            public string quartier { get; set; }
            public string type_ligne { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string kiosque_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var KiosqueInfo = new List<KiosqueInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select  k.id, nom, q.libelle as quartier, t.libelle as type_ligne from kiosque k inner join quartier q on k.quartier_id=q.id inner join type_ligne t on k.type_ligne_id=t.id where k.id='" + kiosque_id + "'";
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
                            KiosqueInfo.Add(new KiosqueInfo { id = rd["id"].ToString().Trim(), nom = rd["nom"].ToString().Trim(), quartier = rd["quartier"].ToString().Trim(), type_ligne = rd["type_ligne"].ToString().Trim() });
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
                Data = KiosqueInfo,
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