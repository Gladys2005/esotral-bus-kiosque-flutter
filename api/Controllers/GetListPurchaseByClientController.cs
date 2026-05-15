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
    public class GetListPurchaseByClientController : ApiController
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

        public class PurchaseListInfo
        {
            public string dateheure_vente { get; set; }
            public string type_ligne_id { get; set; }
            public string libelle_type_ligne { get; set; }
            public string nombre { get; set; }
        }


        // POST api/<controller>
        public JsonResult Post(string client_id, string date_debut, string date_fin, [FromBody]string value)
        {
            string[] result = new string[3];
            var PurchaseListInfo = new List<PurchaseListInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select FORMAT(dateheure_vente, 'yyyyMMddHHmmss') as dateheure_vente,type_ligne_id,L.libelle as libelle_type_ligne, nombre FROM vente_ticket V JOIN (SELECT DISTINCT vente_ticket_id FROM Ticket) T ON T.vente_ticket_id = V.id JOIN type_ligne L ON L.id = V.type_ligne_id WHERE client_puce_id = '" + client_id + "' AND dateheure_vente BETWEEN '" + date_debut + "' and '" + date_fin + "'";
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
                            PurchaseListInfo.Add(new PurchaseListInfo
                            {
                                dateheure_vente = rd["dateheure_vente"].ToString().Trim(),
                                type_ligne_id = rd["type_ligne_id"].ToString().Trim(),
                                libelle_type_ligne = rd["libelle_type_ligne"].ToString().Trim(),
                                nombre = rd["nombre"].ToString().Trim(),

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
                Data = PurchaseListInfo,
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