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
    public class GetAllInfoKiosqueController : ApiController
    {
        public class KiosqueInfo
        {
            public string id { get; set; }
            public string nom { get; set; }
            public string quartier { get; set; }
            public string type_ligne { get; set; }
        }
        public class FirstMissionKiosqueInfo
        {

            public string id { get; set; }
            public string kiosquier_id { get; set; }
            public string kiosque_id { get; set; }
            public string kiosque_nom { get; set; }
            public string kiosque_quartier { get; set; }
            public string kiosque_location { get; set; }
            public string date_debut_prevue { get; set; }
            public string nb_jours { get; set; }
            public string hr_deb { get; set; }
            public string hr_fin { get; set; }
            public string mission_kiosque_id { get; set; }
            public string suspendue { get; set; }
            public string annulation { get; set; }


        }
        // GET api/<controller>
        public IEnumerable<string> Get()
        {
            return new string[] { "value1","value2" };
        }

        // GET api/<controller>/5
        public string Get(int id)
        {
            return "value";
        }

        // POST api/<controller>
        public JsonResult Post(string kiosque_id, string kiosquier_id, [FromBody]string value)
        {
            string[] result = new string[3];
            //List AllList = new List();
            var FirstMissionKiosqueInfo = new List<FirstMissionKiosqueInfo>();
            var KiosqueInfo = new List<KiosqueInfo>();
            List<object> AllInfoBus = new List<object>();


            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
            //GetKiosque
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


            //GetFirstMissionKiosque
            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select m.id as id,m.kiosquier_id as kiosquier_id,m.kiosque_id as kiosque_id, k.nom as kiosque_nom, q.libelle as kiosque_quartier, q.libelle as kiosque_location,FORMAT(date_debut_prevue, 'yyyyMMddHHmmss') as date_debut_prevue ,nb_jours, FORMAT(hr_deb, 'yyyyMMddHHmmss') as hr_deb,FORMAT(hr_fin, 'yyyyMMddHHmmss') as hr_fin, mission_kiosque_id, FORMAT(suspendue, 'yyyyMMddHHmmss') as suspendue,FORMAT(annulation, 'yyyyMMddHHmmss') as annulation from Missions_Kiosques_details m inner join Missions_Kiosques e on m.mission_kiosque_id=e.id inner join kiosque k on m.kiosque_id=k.id  inner join quartier q on k.quartier_id=q.id where m.kiosque_id = '" + kiosque_id + "' and  m.kiosquier_id = '" + kiosquier_id + "'  and FORMAT(e.date_debut_prevue, 'yyyyMMdd')=FORMAT(getutcdate(), 'yyyyMMdd') ORDER BY m.id desc";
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
                            FirstMissionKiosqueInfo.Add(new FirstMissionKiosqueInfo
                            {
                                id = rd["id"].ToString().Trim(),
                                kiosquier_id = rd["kiosquier_id"].ToString().Trim(),
                                kiosque_id = rd["kiosque_id"].ToString().Trim(),
                                kiosque_nom = rd["kiosque_nom"].ToString().Trim(),
                                kiosque_quartier = rd["kiosque_quartier"].ToString().Trim(),
                                kiosque_location = rd["kiosque_location"].ToString().Trim(),
                                date_debut_prevue = rd["date_debut_prevue"].ToString().Trim(),
                                nb_jours = rd["nb_jours"].ToString().Trim(),
                                hr_deb = rd["hr_deb"].ToString().Trim(),
                                hr_fin = rd["hr_fin"].ToString().Trim(),
                                mission_kiosque_id = rd["mission_kiosque_id"].ToString().Trim(),
                                suspendue = rd["suspendue"].ToString().Trim(),
                                annulation = rd["annulation"].ToString().Trim(),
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

            AllInfoBus.Add(KiosqueInfo);
            AllInfoBus.Add(FirstMissionKiosqueInfo);

            return new JsonResult()
            {
                Data = AllInfoBus,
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