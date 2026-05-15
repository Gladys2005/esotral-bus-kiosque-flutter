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
    public class GetCourseParticipantsController : ApiController
    {
        // GET api/<controller>/5
        public string Get(int id)
        {
            return "value";
        }

        public class ParticipantInfo
        {
            public string id_conducteur { get; set; }
            public string id_controleur { get; set; }
            public string id_billetiste { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string mission_detail_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var ParticipantInfo = new List<ParticipantInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select isnull(id_conducteur,0) as id_conducteur, isnull(id_controleur,0) as id_controleur, isnull(id_billetiste,0) as id_billetiste from Missions_details where id='" + mission_detail_id + "'";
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
                            ParticipantInfo.Add(new ParticipantInfo
                            {
                                id_conducteur = rd["id_conducteur"].ToString().Trim(),
                                id_controleur = rd["id_controleur"].ToString().Trim(),
                                id_billetiste = rd["id_billetiste"].ToString().Trim(),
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
                Data = ParticipantInfo,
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