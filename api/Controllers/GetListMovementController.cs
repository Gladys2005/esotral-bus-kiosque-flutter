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
    public class GetListMovementController : ApiController
    {
        // GET api/<controller>/5
        public string Get(int id)
        {
            return "value";
        }

        public class MouvementInfo
        {
            public string id { get; set; }
            public string type_action { get; set; }
            public string parc_id { get; set; }
            public string conducteur_id { get; set; }
            public string date_heure { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string bus_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var MouvementInfo = new List<MouvementInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = " select id,type_action,parc_id,conducteur_id,FORMAT(date_heure, 'yyyyMMddHHmmss') as date_heure from Mouvement_Bus where bus_id='"+bus_id+"'";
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
                            MouvementInfo.Add(new MouvementInfo
                            {
                                id = rd["id"].ToString().Trim(),
                                type_action = rd["type_action"].ToString().Trim(),
                                parc_id = rd["parc_id"].ToString().Trim(),
                                conducteur_id = rd["conducteur_id"].ToString().Trim(),
                                date_heure = rd["date_heure"].ToString().Trim(),
                            });

                        }
                        conn.Close();

                    }
                }
            }
            catch (Exception ex)
            {
                result[0] = "Erreur rencontrée lors de la lecture des données";
                result[1] = ex.ToString();
            }

            return new JsonResult()
            {
                Data = MouvementInfo,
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