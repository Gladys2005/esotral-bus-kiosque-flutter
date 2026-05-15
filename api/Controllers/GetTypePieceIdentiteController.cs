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
    public class GetTypePieceIdentiteController : ApiController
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

        public class TypePieceInfo
        {
            public string id { get; set; }
            public string libelle { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post([FromBody]string value)
        {
            string[] result = new string[3];
            var TypePieceInfo = new List<TypePieceInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select  id, libelle from type_piece";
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
                            TypePieceInfo.Add(new TypePieceInfo { id = rd["id"].ToString().Trim(), libelle = rd["libelle"].ToString().Trim() });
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
                Data = TypePieceInfo,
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