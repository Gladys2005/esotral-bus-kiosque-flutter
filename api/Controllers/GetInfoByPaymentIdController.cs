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
    public class GetInfoByPaymentIdController : ApiController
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

        public class PaiementInfo
        {
            public string montant_restant { get; set; }
            public string montant_a_retourner { get; set; }
        }

        public class CodeQrList
        {
            public string value { get; set; }
        }

        public class Status
        {
            public string StatusCode { get; set; }
            public string StatusMessage { get; set; }
        }



        // POST api/<controller>
        public JsonResult Post(string identifier, [FromBody]string value)
        {
            string[] result = new string[3];
            var PaiementInfo = new List<PaiementInfo>();
            var StatusList = new List<Status>();
            var CodeQrList = new List<CodeQrList>();
            JsonResult JsonResult = new JsonResult();
            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
            SqlConnection conn = new SqlConnection(connString);


            if (identifier.Substring(0, 3) == "vti")
            {
                        conn.Open();
                        SqlCommand cmd = conn.CreateCommand();
                        cmd.CommandText = "select code_qr from ticket where vente_ticket_id= (select vente_ticket_id from paiementmobilevti where info_json='"+identifier+"')";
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
                                CodeQrList.Add(new CodeQrList { value = rd["code_qr"].ToString().Trim() });
                            }
                        }
                        conn.Close();

                        JsonResult.Data = CodeQrList;
                        JsonResult.JsonRequestBehavior = JsonRequestBehavior.AllowGet;

            }

            if (identifier.Substring(0, 3) == "vtn")
            {
                        conn.Open();
                        SqlCommand cmd = conn.CreateCommand();
                        cmd.CommandText = "select count(*) as nbr from ticket where vente_ticket_id=(select vente_ticket_id from paiementmobilevtn where info_json='"+identifier+"')";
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
                                StatusList.Add(new Status { StatusCode = "200", StatusMessage = rd["nbr"].ToString().Trim() + " Tickte(s) crees" });
                            }
                        }
                        conn.Close();

                        JsonResult.Data = StatusList;
                        JsonResult.JsonRequestBehavior = JsonRequestBehavior.AllowGet;

            }

            if (identifier.Substring(0, 3) == "lit")
            {

                        conn.Open();
                        SqlCommand cmd = conn.CreateCommand();
                        cmd.CommandText = "select restant, a_retourner from paiementmobilelit where info_json='" + identifier + "' and heurepaiement is not null";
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
                                PaiementInfo.Add(new PaiementInfo { montant_restant = rd["restant"].ToString().Trim(), montant_a_retourner = rd["a_retourner"].ToString().Trim() });
                            }
                        }
                        conn.Close();

                        JsonResult.Data = PaiementInfo;
                        JsonResult.JsonRequestBehavior = JsonRequestBehavior.AllowGet;

            }

            return JsonResult;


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