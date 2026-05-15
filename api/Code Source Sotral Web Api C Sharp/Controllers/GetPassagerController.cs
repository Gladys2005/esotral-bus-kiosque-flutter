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
    public class GetPassagerController : ApiController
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
            public string nom { get; set; }
            public string prenoms { get; set; }
            public string type_piece_identite { get; set; }
            public string num_piece_identite { get; set; }
            public string photo_identite { get; set; }
            public string photo_passager { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string type_piece_identite,string num_piece_identite, [FromBody]string value)
        {
            string[] result = new string[3];
            var UserInfo = new List<UserInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select  id, nom, prenoms, type_piece_identite_id, num_piece_identite, photo_piece_identite, photo_passager from users where type_piece_identite_id='" + type_piece_identite + "' and num_piece_identite='" + num_piece_identite + "'";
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
                            UserInfo.Add(new UserInfo { id = rd["id"].ToString().Trim(), nom = rd["nom"].ToString().Trim(), prenoms = rd["prenoms"].ToString().Trim(), type_piece_identite = rd["type_piece_identite_id"].ToString().Trim(), num_piece_identite = rd["num_piece_identite"].ToString().Trim(), photo_identite = rd["photo_piece_identite"].ToString().Trim(), photo_passager = rd["photo_passager"].ToString().Trim() });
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