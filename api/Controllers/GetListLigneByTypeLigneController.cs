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
    public class GetListLigneByTypeLigneController : ApiController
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

        public class PointInfo
        {
            public string id { get; set; }
            public string id_pointA { get; set; }
            public string nom_point_A { get; set; }
            public string ville_pointA { get; set; }
            public string type_pointA { get; set; }

            public string id_pointB { get; set; }
            public string nom_point_B { get; set; }
            public string ville_pointB { get; set; }
            public string type_pointB { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string type_ligne_id, string type_ligne_libelle,[FromBody]string value)
        {
            string[] result = new string[3];
            var PointInfo = new List<PointInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select t.id as id, point_id_A as id_pointA, p.nom_point as nom_point_A, p.ville as ville_pointA,ty.libelle as type_pointA, point_id_B as id_pointB, pr.nom_point as nom_point_B, pr.ville as ville_pointB,typ.libelle as type_pointB from Ligne_Bus t inner join type_ligne l on t.type_ligne_id=l.id inner join Points p on t.point_id_A=p.id inner join Points pr on  t.point_id_B=pr.id inner join type_point ty on ty.id=p.type_point inner join type_point typ on typ.id=pr.type_point where t.type_ligne_id='" + type_ligne_id + "' OR (ty.libelle='" + type_ligne_libelle + "' OR typ.libelle='" + type_ligne_libelle + "')";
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
                            PointInfo.Add(new PointInfo
                            {
                                id = rd["id"].ToString().Trim(),
                                id_pointA = rd["id_pointA"].ToString().Trim(),
                                nom_point_A = rd["nom_point_A"].ToString().Trim(),
                                ville_pointA = rd["ville_pointA"].ToString().Trim(),
                                type_pointA = rd["type_pointA"].ToString().Trim(),

                                id_pointB = rd["id_pointB"].ToString().Trim(),
                                nom_point_B = rd["nom_point_B"].ToString().Trim(),
                                ville_pointB = rd["ville_pointB"].ToString().Trim(),
                                type_pointB = rd["type_pointB"].ToString().Trim(),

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
                Data = PointInfo,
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