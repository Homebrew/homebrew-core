class Darnit < Formula
  include Language::Python::Virtualenv

  desc "MCP server and CLI for declarative compliance auditing of software projects"
  homepage "https://github.com/darnitdevorg/darnit"
  url "https://files.pythonhosted.org/packages/a5/48/766133cac670c6048d1e12ae9c6eff07ef0dd91a341277496a213f7ead4a/darnit_mcp-0.1.1.tar.gz"
  sha256 "82ab48d08cde8030fe09799dccacd57a7130eb0f8e255ef5c0ee32a69c3b6586"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "803c63f880437d40a5bac71ab9fe09385b9129a0772446d0d42021af86d2f455"
    sha256 cellar: :any, arm64_golden_gate: "603064aeb0ac051301fab18b17ff7dfd2c7d8a3dd45705b161af14cbc1362516"
    sha256 cellar: :any, arm64_tahoe:       "44e741cc2c4bd374fb940c086979c5390c8bcce5bf091855cbcec692f30291a1"
    sha256 cellar: :any, arm64_sequoia:     "65ea775fc69c78ab45da4bc770b78dcd6081895fceed59b8d5ff6bfce6a820e4"
    sha256 cellar: :any, arm64_linux:       "6079298223244a4b70ed34950462bf2f64c1a2c29e2897dfc18306040ef90db1"
    sha256 cellar: :any, x86_64_linux:      "b720c4cbc4069fcb41fb8c88222cd3c72c02e01f34a248504bb95c175b107c10"
  end

  depends_on "pybind11" => :build # for google-re2
  depends_on "rust" => :build # for jiter, pendulum

  depends_on "certifi" => :no_linkage
  depends_on "cryptography" => :no_linkage
  depends_on "libyaml"
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"
  depends_on "re2"
  depends_on "rpds-py" => :no_linkage

  pypi_packages exclude_packages: [
    "certifi",
    "cryptography",
    "pydantic",
    "rpds-py",

    # darnit 0.1.1 requires `<1.8`, which lacks a PyPI sdist; resolved on main for `>=1.8`:
    # https://github.com/darnitdevorg/darnit/issues/268
    "tree-sitter-language-pack",
  ]

  resource "anthropic" do
    url "https://files.pythonhosted.org/packages/e6/44/5c48d9632b65c716ad35d096a079766c2a3729cb5021f6cfdcc0276ae2c5/anthropic-2.22.0.tar.gz"
    sha256 "333df25d6a10e8aae62fd132ebe2571b2eba141cd13d451c588e2743d60031c4"
  end

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "cel-python" do
    url "https://files.pythonhosted.org/packages/61/4e/f821948a5bbd7a98a218720f831a62216f79a98e43b13d9ab2f98e37c5f8/cel_python-0.5.0.tar.gz"
    sha256 "3eb0a619e8df0f338d0430cda01427a742e77e3c433a1c7c3ebd409cd804c45a"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "darnit-baseline" do
    url "https://files.pythonhosted.org/packages/4e/3c/d0659acb94f8dfcae368a7ab597585338faaf6802899fc602a179ec01c05/darnit_baseline-0.1.1.tar.gz"
    sha256 "423c7e3fe68a2c5ea7c59f7e6a1fcd46938beeb3566b71d19c48e9f6c5e90193"
  end

  resource "darnit-core" do
    url "https://files.pythonhosted.org/packages/9e/6b/a7ec97e6417571ed946f11b5bf6a62ff063d6335f0f53e12f8b424a047ca/darnit_core-0.1.1.tar.gz"
    sha256 "9ef81d65b388ba1e85db8f2632b239dd719db74a48cb7b0ed0d0bd1a0fbafbd7"
  end

  resource "darnit-gittuf" do
    url "https://files.pythonhosted.org/packages/cf/fa/754ae98ff315ef09dc04101e0aa3a00e741fabb51644bdc389bb6103d0ae/darnit_gittuf-0.1.1.tar.gz"
    sha256 "d8a6f319aa6266798fc9e12679f3ad5b78b1005e60bc3e953a9960ee454cbce7"
  end

  resource "darnit-reproducibility" do
    url "https://files.pythonhosted.org/packages/71/09/16bba141893f95f0ff6b0381b181fb17cfa45c78b7f3bfe322817f400eee/darnit_reproducibility-0.1.1.tar.gz"
    sha256 "69b9c2e17cc0cf196c9aae03f9a317847254922fa8a646dd0db60358a323cba6"
  end

  resource "dnspython" do
    url "https://files.pythonhosted.org/packages/76/49/900383b471c645a3c397f47b3211d1fcecb3a540c98f683494cdf86b33de/dnspython-2.9.2.tar.gz"
    sha256 "8d4d39a513e649d634004ce4d39ade2352efcea472a0247535a5c2d18a9d7ba9"
  end

  resource "docstring-parser" do
    url "https://files.pythonhosted.org/packages/e0/4d/f332313098c1de1b2d2ff91cf2674415cc7cddab2ca1b01ae29774bd5fdf/docstring_parser-0.18.0.tar.gz"
    sha256 "292510982205c12b1248696f44959db3cdd1740237a968ea1e2e7a900eeb2015"
  end

  resource "email-validator" do
    url "https://files.pythonhosted.org/packages/c0/4d/f5e9d9de19f4b8f9e33d802fe3efb0ef96e88d4d6d45d604f335bef2f1ef/email_validator-2.4.0.tar.gz"
    sha256 "be487bc50bc3bd832a98515a55a15649d9bec06d954fa178663190714b6c4ee1"
  end

  resource "genai-prices" do
    url "https://files.pythonhosted.org/packages/b6/77/b3350463b7127569c6462fdcbcac384d17ffa3663c1be64a71cf43065ef5/genai_prices-0.4.0.tar.gz"
    sha256 "acf76956122ddb79c9e6a0fc4991955f79fe083b9cc4ba0f083b2af264744024"
  end

  resource "google-re2" do
    url "https://files.pythonhosted.org/packages/60/17/6f4b92aa26860a5e9594addcd3511e9f58edde60a6c541c8064c8bbd420f/google_re2-1.1.20261208.tar.gz"
    sha256 "5698d1fd7936d13267d16234db874856c8b8ee85764b9537cfc7d4c09ef82951"
  end

  resource "griffelib" do
    url "https://files.pythonhosted.org/packages/36/e2/0f5d8ed08766bc6dcd3eebf5a6623d83cbca33a6e4c90aef57156ce745ad/griffelib-2.4.1.tar.gz"
    sha256 "40c028dd2e623f464423f0e11e3c553158f1cf4f1368239a370534d73e1407ff"
  end

  resource "h11" do
    url "https://files.pythonhosted.org/packages/01/ee/02a2c011bdab74c6fb3c75474d40b3052059d95df7e73351460c8588d963/h11-0.16.0.tar.gz"
    sha256 "4e35b956cf45792e4caa5885e69fba00bdbc6ffafbfa020300e549b208ee5ff1"
  end

  resource "httpcore" do
    url "https://files.pythonhosted.org/packages/06/94/82699a10bca87a5556c9c59b5963f2d039dbd239f25bc2a63907a05a14cb/httpcore-1.0.9.tar.gz"
    sha256 "6e34463af53fd2ab5d807f399a9b45ea31c3dfa2276f15a2c3f00afff6e176e8"
  end

  resource "httpcore2" do
    url "https://files.pythonhosted.org/packages/5b/0a/1876043c01e3b70e99f7191e7ee27d7814ce78c53bbd45192fe49b4b1f1d/httpcore2-2.18.1.tar.gz"
    sha256 "102fedc5041ea203b7776445c5a3a41566d8225b030a4bb33cd9c7486645cd5e"
  end

  resource "httpx" do
    url "https://files.pythonhosted.org/packages/9a/d5/b4d2c4d397b7c0222635cd069098f232fb5cba31f6749e77b339e263b52c/httpx-0.29.0.tar.gz"
    sha256 "700928ee6c1f4213795e67c47eba8f8553639069fea89199f71d654e38edc593"
  end

  resource "httpx-sse" do
    url "https://files.pythonhosted.org/packages/0f/4c/751061ffa58615a32c31b2d82e8482be8dd4a89154f003147acee90f2be9/httpx_sse-0.4.3.tar.gz"
    sha256 "9b1ed0127459a66014aec3c56bebd93da3c1bc8bb6618c8082039a44889a755d"
  end

  resource "httpx2" do
    url "https://files.pythonhosted.org/packages/07/34/15ac43ec1628a2528169ae86189ebdfa59bf7987e75fe3060a858f3c0902/httpx2-2.18.1.tar.gz"
    sha256 "f88c9d269efd0b6ee4a8e646a58d2729e91deca8573c99b735de5c9623cb58d6"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "jiter" do
    url "https://files.pythonhosted.org/packages/9a/20/8c1f26cf52b727ffa85be9d914f43ddc99c9480a92730590e558968ce637/jiter-0.21.0.tar.gz"
    sha256 "7c16b3907517644790b72a5c1616096caf355a018ef4431273b15493ce0b1eb8"
  end

  resource "jmespath" do
    url "https://files.pythonhosted.org/packages/d3/59/322338183ecda247fb5d1763a6cbe46eff7222eaeebafd9fa65d4bf5cb11/jmespath-1.1.0.tar.gz"
    sha256 "472c87d80f36026ae83c6ddd0f1d05d4e510134ed462851fd5f754c8c3cbb88d"
  end

  resource "jsonschema" do
    url "https://files.pythonhosted.org/packages/b3/fc/e067678238fa451312d4c62bf6e6cf5ec56375422aee02f9cb5f909b3047/jsonschema-4.26.0.tar.gz"
    sha256 "0c26707e2efad8aa1bfc5b7ce170f3fccc2e4918ff85989ba9ffa9facb2be326"
  end

  resource "jsonschema-specifications" do
    url "https://files.pythonhosted.org/packages/19/74/a633ee74eb36c44aa6d1095e7cc5569bebf04342ee146178e2d36600708b/jsonschema_specifications-2025.9.1.tar.gz"
    sha256 "b540987f239e745613c7a9176f3edb72b832a4ac465cf02712288397832b5e8d"
  end

  resource "lark" do
    url "https://files.pythonhosted.org/packages/da/34/28fff3ab31ccff1fd4f6c7c7b0ceb2b6968d8ea4950663eadcb5720591a0/lark-1.3.1.tar.gz"
    sha256 "b426a7a6d6d53189d318f2b6236ab5d6429eaf09259f1ca33eb716eed10d2905"
  end

  resource "logfire-api" do
    url "https://files.pythonhosted.org/packages/a5/96/f88ca441df428d281080c4840afe4817c443c3bb59486b79daa3c1e8575d/logfire_api-6.2.0.tar.gz"
    sha256 "f4583a9c818fc4638a53d43c2de8f8850eeac897272db674548db14775db97ea"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "mcp" do
    url "https://files.pythonhosted.org/packages/ba/93/0142dc84a666daf8ad51a34268f34c12fd6fda4f3810c4be2504eecc8212/mcp-1.30.0.tar.gz"
    sha256 "445414625fce5c295faa505bb11bacece661ab6f4028d57c935db57820b7a3e4"
  end

  resource "opentelemetry-api" do
    url "https://files.pythonhosted.org/packages/ce/34/4c10355ecd42186c1b6585ec1bb8515e7ea2b62aa271664feb60f723e9e1/opentelemetry_api-1.46.2.tar.gz"
    sha256 "8d740299afccbd592fce4e3b37cb48f5f4719ed1ace5415b6e5db9654725ad16"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "pendulum" do
    url "https://files.pythonhosted.org/packages/d8/3f/345b5bc712ce806f3b5fbce6eea141f46713b2c1a7654eaead1b2593d5a1/pendulum-3.3.0.tar.gz"
    sha256 "9aceb5b24e9f55381df08187397e88546b5ba82f698b741cbf1a05c5e2369116"
  end

  resource "pydantic-ai-slim" do
    url "https://files.pythonhosted.org/packages/c7/7e/dd7b065fd90fd1bf3c2a5a3be1657dfdddadc7dc7822f7ca6eeddff49d09/pydantic_ai_slim-2.82.0.tar.gz"
    sha256 "be9bc7c12e41fdd7c80e3f2fe97de7a6c808c6d9e8bb4550635f933d1e80a878"
  end

  resource "pydantic-graph" do
    url "https://files.pythonhosted.org/packages/2b/47/8d7d966bf91a081040929e628d4d81738eba392c3ee036ec668d5829ba2f/pydantic_graph-2.82.0.tar.gz"
    sha256 "6da1233719e07bb2c37f522a3602cc5524d6c7f88d9b4e451b769ece475a8204"
  end

  resource "pydantic-settings" do
    url "https://files.pythonhosted.org/packages/5b/4f/bc9ffaa137ad0f0b0391632531e089cb0a6cfc879d7ef3185cfc00af60ab/pydantic_settings-2.16.4.tar.gz"
    sha256 "673acf91cd87e608bdebb9fe45796ba643714357299f9484642d5601b145b508"
  end

  resource "pyjwt" do
    url "https://files.pythonhosted.org/packages/43/ea/5194e52748b0da83d71e082d75496eaec6e58f419f5e184786ded517e6a9/pyjwt-2.15.1.tar.gz"
    sha256 "4f259e80cdfb6b3fc18a7de51fd1ef9ec79652f25019bae68975ca2468a34df8"
  end

  resource "python-dateutil" do
    url "https://files.pythonhosted.org/packages/18/39/b3927f3616f6223832f9b760e4208e8a7c7e1dea2b4d9ad7d32a5d214c3a/python_dateutil-4.0.0.tar.gz"
    sha256 "d7295ff14fdc0f92f662100bfb6c551d160ca090f2939f1ec5b9794265c03f06"
  end

  resource "python-dotenv" do
    url "https://files.pythonhosted.org/packages/74/26/2fbeedb218a787a5eea551c7532cac4e009f83d689dd2faa0d0353473f86/python_dotenv-1.2.4.tar.gz"
    sha256 "f0d53e69935a851c0dcc78f3ab7aaccd8cabef0b92382b576b824212902873c0"
  end

  resource "python-multipart" do
    url "https://files.pythonhosted.org/packages/a1/e5/e7515a770824d83f30ac7cc805b22dc9b9967d3e79b24c37c4beb1184f68/python_multipart-0.0.36.tar.gz"
    sha256 "3468d7e9f2d72ccd7d649b99318df3253de0b4c67f2a6db83fd5f40a01d63dcd"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "referencing" do
    url "https://files.pythonhosted.org/packages/22/f5/df4e9027acead3ecc63e50fe1e36aca1523e1719559c499951bb4b53188f/referencing-0.37.0.tar.gz"
    sha256 "44aefc3142c5b842538163acb373e24cce6632bd54bdb01b21ad5863489f50d8"
  end

  resource "ruamel-yaml" do
    url "https://files.pythonhosted.org/packages/c7/3b/ebda527b56beb90cb7652cb1c7e4f91f48649fbcd8d2eb2fb6e77cd3329b/ruamel_yaml-0.19.1.tar.gz"
    sha256 "53eb66cd27849eff968ebf8f0bf61f46cdac2da1d1f3576dd4ccee9b25c31993"
  end

  resource "sniffio" do
    url "https://files.pythonhosted.org/packages/a2/87/a6771e1546d97e7e041b6ae58d80074f81b7d5121207425c964ddf5cfdbd/sniffio-1.3.1.tar.gz"
    sha256 "f4324edc670a0f49750a81b895f35c3adb843cca46f0530f79fc1babb23789dc"
  end

  resource "sse-starlette" do
    url "https://files.pythonhosted.org/packages/e5/74/65d52700401033bd2a0f230f92d909c66e08057a8adbe910acf5ad77bce0/sse_starlette-4.0.1.tar.gz"
    sha256 "9c17694696fc98f91a5bf2b358c9e2d6c9269e44ad452f4f8feb5c124dcc9e38"
  end

  resource "starlette" do
    url "https://files.pythonhosted.org/packages/48/bb/3d8757f21e9a53d9035c9eb039a777047139a16bfdbedfc7a58241c3d914/starlette-1.10.0.tar.gz"
    sha256 "b8399098d4c1e3522734f7235dc79b1fc967f96cf139c81e0fa30479e0685f9b"
  end

  resource "truststore" do
    url "https://files.pythonhosted.org/packages/ee/9f/c5201d42a484c061e528825fc8e2d565f5abd50a4ced6fb7d29c4ec99b2b/truststore-0.10.5.tar.gz"
    sha256 "30d36967ccaded5cbb38d602c433f53600036c79d502f4533a49b60a03bbefcd"
  end

  resource "tzdata" do
    url "https://files.pythonhosted.org/packages/7a/29/6a1391d31cd00ff9e927215a224a880e1e84e826b64ba80a499e51c074d8/tzdata-2026.6.tar.gz"
    sha256 "85d2cd9c09f81f0bb29db27759fc83af4f1e620efb814f8c5bf8b4cc4feece6d"
  end

  resource "uvicorn" do
    url "https://files.pythonhosted.org/packages/2c/8f/89bff6f7703a2663a234374ee3ae9ec6b99815cb4cfbec2b9f78f781b749/uvicorn-0.58.0.tar.gz"
    sha256 "fa388b2da85283ab6fe2d656cff2c5e067c510b10db907ef71b5903deca4c62f"
  end

  allow_network_access! :build

  def install
    # google-re2 builds its own re2 with Bazel when GITHUB_ACTIONS is set; use the brewed re2 instead
    ENV.delete "GITHUB_ACTIONS"
    # google-re2 builds with Abseil's headers, which require C++17
    ENV.append "CXXFLAGS", "-std=c++17"

    virtualenv_install_with_resources
    bin.install_symlink libexec/"bin/darnit"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/darnit --version")

    (testpath/"LICENSE").write "MIT License\n" # pass OSPS-LE-01.01
    touch testpath/"foo.bin" # fail OSPS-QA-05.01, which exercises the dependencies CEL, google-re2, and pendulum
    output = shell_output("#{bin}/darnit audit " \
                          "--framework=openssf-baseline " \
                          "--include=OSPS-LE-01.01,OSPS-QA-05.01 " \
                          "--output=json", 1)
    results = JSON.parse(output)["results"].to_h { |result| result.values_at("id", "status") }
    assert_equal({ "OSPS-LE-01.01" => "PASS", "OSPS-QA-05.01" => "FAIL" }, results)

    # Keep stdin open until responses are read to avoid an EOF race
    IO.popen([bin/"darnit", "serve", "--framework=openssf-baseline"], "r+") do |io|
      params = { protocolVersion: "2025-03-26", capabilities: {}, clientInfo: { name: "homebrew", version: "1.0" } }
      io.puts JSON.generate(jsonrpc: "2.0", id: 1, method: "initialize", params:)
      assert_match "openssf-baseline", io.readline

      io.puts JSON.generate(jsonrpc: "2.0", method: "notifications/initialized")
      io.puts JSON.generate(jsonrpc: "2.0", id: 2, method: "tools/list", params: {})
      assert_match "audit_openssf_baseline", io.readline
    end
  end
end
