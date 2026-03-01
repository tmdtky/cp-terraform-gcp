locals {
  env                    = "stg"
  account_id             = "043309350350"
  region                 = "ap-northeast-1"
  base_host              = "stg.cloud-pratica.com"
  slack_metrics_host     = "sm.${local.base_host}"
  slack_metrics_api_host = "sm-api.${local.base_host}"
  cost_api_host          = "cost-api.${local.base_host}"
  static_kirara_host     = "static-kirara.${local.base_host}"
  public_subnet_ids = [
    module.subnet.id_public_1a,
    module.subnet.id_public_1c,
  ]
  private_subnet_ids = [
    module.subnet.id_private_1a,
    module.subnet.id_private_1c,
  ]
  private_subnet_cidr_blocks = [
    module.subnet.cidr_block_private_1a,
    module.subnet.cidr_block_private_1c,
  ]
  // MEMO: Amplifyはコンソール管理の方が生産性が高いため、ローカル変数で参照する
  amplify_domain_name_slack_metrics = "develop.dwgwmqyenb7d6.amplifyapp.com"
  enable_datadog_integration        = false
  allowed_power_user_account_ids = [
    "481665114601", // ゆうすけ
    "061039761612", // suzuki shinnosuke
    "050752654807", // Masahiro Nakamura
    "209479291256", // Yota K
    "746669215874", // ミツ
    "820242933554", // Ryosuke
    "678817682303", // たいち
    "645437362078", // Tom
    "654768914803", // くの
    "700526300827", // KENGOL
    "833660968954", // しょう
    "960491734858", // Genki Hirano
    "640107381085", // ゆうき
    "350681797818", // かわそん
    "013565030095", // fumi
    "174800266987", // Mr.K
    "219967435129", // k-watanabe
    "245040175696", // ryokino
    "135511470184", // kohei abe
    "114656394288", // かずや
    "569025214545", // KG
    "454592823311", // ひろし
    "104573823749", // ichio
    "518382206163", // takahiro
    "578034689836", // りゅうたろう
    "254159010349", // mk
    "810832168306", // torihazi
    "195389696122", // asahi
    "440764891668", // けしを
    "022691690508", // kensuke
    "230197689348", // TaKeDa
    "297473909971", // taisuke
    "085366697960", // mizuki
    "407927039303", // かじ
    "002334051806", // こばりょう
    "786193448834", // Yu Hasebe
    "321037115959", // kana
    "712155057305", // Kazuki
    "111959084407", // skipeverylunch
    "555199228026", // ippei
    "387917827997", // たん
    "217777497568", // Naoki
    "322609035005", // ryo yamaguchi
    "699482882653", // So
    "925774240033", // tama
    "484433281973", // Kazuya Yoshimura
    "556683673674", // yanyu
    "564706812498", // Ryuta
    "602951638830", // sawada
    "175076060465", // kosuke
    "871826697066", // くま
    "436637926125", // harayu
    "343935324672", // 歩兵
    "743987183363", // Tomoya Ashida
    "657276360533", // ぎゅう
    "437799328035", // いさわしゅん
    "584197592315", // 大塚
    "023381192612", // ゆいた
    "920310277726", // あーる社長
    "107881029014", // ひろあき
    "969566116686", // kitarou
    "541765610649", // なっしー
    "165115313503", // はやと
    "560088568964", // kuri
    "527248152772", // ssenoo
    "006176030441", // Ryu
    "311603531675", // rkadowaki
    "486907971957", // nao
    "325438605087", // すけきよ
    "048356440586", // ひらの
    "673586849692", // げん
    "947685297978", // potesen
    "331221168704", // meimei
    "039781381824", // Kennosuke
    "488639172203", // sekime
    "911950667005", // nagata-kohki
    "221423660130", // dan
    "582465846937", // すずき(も)
    "526015377509", // こーいち
    "391939718873", // satoshi
    "480957638549", // かわしま
    "447123495075", // キタデ
    "061291496920", // しゃま
    "459722926052", // ふじかわ
    "659312686336", // 加藤
    "914788356389", // ShunSakakida
    "706004250667", // ssk
    "207372969623", // Kou
    "189796657098", // アル
    "207151052375", // 後藤
    "880405169549", // yukitada
    "572929969386", // kazu
    "914337380772", // Ippei Shimizu
    "628475585207", // kishi
    "982592308529", // Rina
    "066255738895", // yusa
    "216571348316", // hide
    "780136995917", // kohei hamaji
    "837368659288", // Makoto Okada
    "407928722132", // はー
    "874831692140", // Kiyoshi Yamashita
    "545750751901", // Marie Suzuki
    "424848769759", // いたる
    "141144598277", // Mataita
    "069908900637", // KOKI TAMURA
    "928341811790", // higashi
    "251698526946", // miura
    "529745008221", // Tatsuya
    "835248216267", // yusuke
    "198666613942", // yuko
    "668751951021", // mzmt
    "909155336941", // shiro
    "454762694096", // v8
    "374146079343", // ナス
    "808537413492", // Keigo
    "178788708805", // Yuto
    "045633897342", // yoshida
    "867267088930", // kazumu
    "021034520527", // hiroyuki
    "562790289053", // shunya
    "837368659303", // akira yoshida
    "264426278031", // こういち
    "009627016196", // imai
    "937554352069", // yuki
    "024579064214", // Minami
    "438377421377", // shingu
    "816361908130", // ツナ
    "888411140721", // kenya
    "341083261602", // たけむー
    "371016420150", // めかぶ
    "635054838153", // tommy
    "376798131918", // しげ
    "143471984269", // 智樹
    "263650262168", // junichiro
    "190446415624", // maki
    "209082373704", // yourch
    "210454360166", // kento oguri
    "832843291798", // Hiroshi
    "438679586993", // Daichi
    "776996148981", // taka
    "072054739114", // atuhiro sakai
    "003100375784", // Junpei
    "654997429896", // kay
  ]                 // end of allowed_power_user_account_ids

  // datadog course
  services = {
    cost-aggregator = {
      image_tag = "23d2fe6"
    }
    cost-provider = {
      image_tag = "4714cdc"
    }
  }
  slack_team_id = "T088SK8B43U" // Cloud Pratica STGワークスペース
  slack_channel_ids = {
    ntf_alarm = "C09C4R1RAUQ"
  }
  // retrieve from secret manager
  datadog_keys = jsondecode(
    data.aws_secretsmanager_secret_version.datadog_keys.secret_string
  )
  datadog_site                       = "ap1.datadoghq.com"
  datadog_apm_view_url_cost_provider = "https://ap1.datadoghq.com/apm/entity/service%3Acost-provider?dependencyMap.showNetworkMetrics=false&deployments=qson%3A%28data%3A%28hits%3A%28selected%3Aversion_count%29%2Cerrors%3A%28selected%3Aversion_count%29%2Clatency%3A%28selected%3Ap95%29%2CtopN%3A%2110%29%2Cversion%3A%210%29&env=stg&fromUser=false&graphType=flamegraph&groupMapByOperation=null&operationName=http.request&panels=qson%3A%28data%3A%28%29%2Cversion%3A%210%29&shouldShowLegend=true&spanKind=server&traceQuery=&start=1762381862440&end=1762385462440&paused=false"
}

data "aws_secretsmanager_secret_version" "datadog_keys" {
  secret_id = "datadog-keys-${local.env}"
}

/************************************************************
Secret情報を以下に記載する。値は.envrcにて設定する。
************************************************************/
#variable "slack_bot_token" {}
