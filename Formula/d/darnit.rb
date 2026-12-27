class Darnit < Formula
  include Language::Python::Virtualenv

  desc "MCP server and CLI for declarative compliance auditing of software projects"
  homepage "https://github.com/darnitdevorg/darnit"
  url "https://files.pythonhosted.org/packages/b3/8c/76fffd423b29d5eebdc4207bd45b78ed20f1b2e284add9b75f7a841ca74d/darnit_mcp-0.2.0.tar.gz"
  sha256 "19dee3d78dcfe5bd1fad60dd9610e4fd5fe42a990afbce1f47dbaa5161fae994"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "530e03511261dd050ab7a7fecd753847f7239e35834dfac28e374c8d405e54f8"
    sha256 cellar: :any, arm64_golden_gate: "2bd555454ba662dd8869c018a808f249d4347494ef3752d078d8e3d9658960b1"
    sha256 cellar: :any, arm64_tahoe:       "202b04d8d54f85282004599fee112613e7b5e8a644cdf212409602801fbd7a7a"
    sha256 cellar: :any, arm64_sequoia:     "d1d1531c5d35f1a8235397ac472b6c3ae5cd4b6a0ddfdd2020351fa8e969bac1"
    sha256 cellar: :any, arm64_linux:       "be85e0ef5e6d4b8c1bd622f84eb99bac4e449f7cfb227d7f0e9bd8f2c9a8dc92"
    sha256 cellar: :any, x86_64_linux:      "88f9a3b5e18dbdc2d14a0adf2bc29bc4a56c7d0dd006b95dea37f3d837d2f924"
  end

  depends_on "pkgconf" => :build # for rfc3161-client
  depends_on "pybind11" => :build # for google-re2
  depends_on "rust" => :build # for jiter, pendulum, rfc3161-client, tiktoken

  depends_on "certifi" => :no_linkage
  depends_on "cryptography" => :no_linkage
  depends_on "libyaml"
  depends_on "openssl@4" # for rfc3161-client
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
    url "https://files.pythonhosted.org/packages/31/94/a4b57d2f5cf40b4c63b06320da3e382cd7c663b1ebcbdc572916ee46b5cb/anthropic-2.25.0.tar.gz"
    sha256 "9e0c638dd9a94676220197762e23d85757c2e176e58100b8a3d46d1e99dcd6b5"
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

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "darnit-amber" do
    url "https://files.pythonhosted.org/packages/9c/9c/71e792ef262967723f2fecdcb0ad6d9c0998df4ad491e23ea2b41b3e3746/darnit_amber-0.2.0.tar.gz"
    sha256 "3de91466d886912bc16313000a3507d89f12bfe5f59763fc05231b0094fc8ef3"
  end

  resource "darnit-baseline" do
    url "https://files.pythonhosted.org/packages/67/87/28252ec1f2964d1848d8783269175b24104a0674e7f73b5140c655f79747/darnit_baseline-0.2.0.tar.gz"
    sha256 "77999c5a352cd4963f7db45c044c6fce03bb48c9cb4bc7ef4732bbc30fe78e67"
  end

  resource "darnit-core" do
    url "https://files.pythonhosted.org/packages/66/97/5614d4bc9e3ad50e0b4b0562865dfb06f503b3fb0d20ee3c1fda5a6a917a/darnit_core-0.2.0.tar.gz"
    sha256 "c7aca8ed51ea69a303bc1e3c8f81db7b16d5e4f1d53a43cd49c1dc145db693bb"
  end

  resource "darnit-gittuf" do
    url "https://files.pythonhosted.org/packages/bf/d2/7749123734da192a10cd8932e3e9490d59257a264a53d2bafd0cebaea82e/darnit_gittuf-0.2.0.tar.gz"
    sha256 "13d6157c475bc83cc836c5c6a38907979b3b0475b72b4431752bf0bf82ccf4ed"
  end

  resource "darnit-reproducibility" do
    url "https://files.pythonhosted.org/packages/5b/82/328a337210b78d20ccbf27338bcd589cc9b95a416e99cc377ae9e143d977/darnit_reproducibility-0.2.0.tar.gz"
    sha256 "e5aaba4086a0d3e68f6520debe2982ab131391a930d5ecb25c2c4796f67e5408"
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
    url "https://files.pythonhosted.org/packages/2b/f5/0eff10cc379be35940b1ff315521f82d079577b0274a0431c52e70f1f78e/genai_prices-0.4.1.tar.gz"
    sha256 "e4e439fce1134014e2737fd0d56d9db77a7c4978248fc75ce711921d40d480ba"
  end

  resource "google-re2" do
    url "https://files.pythonhosted.org/packages/60/17/6f4b92aa26860a5e9594addcd3511e9f58edde60a6c541c8064c8bbd420f/google_re2-1.1.20261208.tar.gz"
    sha256 "5698d1fd7936d13267d16234db874856c8b8ee85764b9537cfc7d4c09ef82951"
  end

  resource "griffelib" do
    url "https://files.pythonhosted.org/packages/ca/bc/221710187cb9739b178bf3638bbe74928cde13bb95bd974d47eb162e6428/griffelib-2.5.0.tar.gz"
    sha256 "9b920dc4da5bcd5bd14b34a8bc5e757ac43f2b03e580836aaf393210fcec6375"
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
    url "https://files.pythonhosted.org/packages/b0/7d/326e14a6cefea596280dabd176cdd5c3dc81eb26e5df68105b74c6015661/httpcore2-2.18.2.tar.gz"
    sha256 "a794e9d7aecebfa87b67cb0d1b4db07eb307ffb7775c6c95c7f9de2e7b1c791d"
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
    url "https://files.pythonhosted.org/packages/87/14/df83a1a4c537d28c33ad5aaa023e3bfb8d30ba362b11786c13e3424dcf82/httpx2-2.18.2.tar.gz"
    sha256 "2efbda213d2f2d3dc92516b7269b18f038fde2abdaaec9a57f14fa169fee22db"
  end

  resource "id" do
    url "https://files.pythonhosted.org/packages/6d/04/c2156091427636080787aac190019dc64096e56a23b7364d3c1764ee3a06/id-1.6.1.tar.gz"
    sha256 "d0732d624fb46fd4e7bc4e5152f00214450953b9e772c182c1c22964def1a069"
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
    url "https://files.pythonhosted.org/packages/aa/19/f4244b34c1d71b8d8d1af6d5b1f31cdca4cd375fc98d8e9cdd153fe54470/logfire_api-6.3.0.tar.gz"
    sha256 "5605b2f6a7271f3436e4397736aa65ebff8f260fec09a7b9e062b6c4b714cc4e"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "mcp" do
    url "https://files.pythonhosted.org/packages/ba/93/0142dc84a666daf8ad51a34268f34c12fd6fda4f3810c4be2504eecc8212/mcp-1.30.0.tar.gz"
    sha256 "445414625fce5c295faa505bb11bacece661ab6f4028d57c935db57820b7a3e4"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "openai" do
    url "https://files.pythonhosted.org/packages/b5/6e/ef3676470109552dd10d01c767ac68cb1cdcf8cef4c0ec08509b9920d43c/openai-3.76.1.tar.gz"
    sha256 "04d08c01d7ed55cee7adb92476b4832f17f153e361acd8c7beb7f719cde89201"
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

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
  end

  resource "pydantic-ai-slim" do
    url "https://files.pythonhosted.org/packages/0f/dc/609ab0c41a2c33dd4698484410897d9412d82c063afb4a56b7c0f335da32/pydantic_ai_slim-2.84.0.tar.gz"
    sha256 "4207244c0dd502b7119f932ce43035ce1b2dffbdf613f1332385fe74410ae8a7"
  end

  resource "pydantic-graph" do
    url "https://files.pythonhosted.org/packages/75/0b/d41edea6fe2c00c2e3820384aba5b2c06fa8bf06ab3629650d5bfafaff4a/pydantic_graph-2.84.0.tar.gz"
    sha256 "e4d833c4206e65aa948062d3ea739d22dd7002394133582c2fb24e1f928d02ca"
  end

  resource "pydantic-settings" do
    url "https://files.pythonhosted.org/packages/5b/4f/bc9ffaa137ad0f0b0391632531e089cb0a6cfc879d7ef3185cfc00af60ab/pydantic_settings-2.16.4.tar.gz"
    sha256 "673acf91cd87e608bdebb9fe45796ba643714357299f9484642d5601b145b508"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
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
    url "https://files.pythonhosted.org/packages/fa/17/7e96d50b03f937bdd5702269da3c680d4fcd483f29d7caa6a38696332743/python_multipart-0.0.37.tar.gz"
    sha256 "fb853e2f2e160cd6139a296c638bb656ab78c5fd37ae07b73e50801b7d936808"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "referencing" do
    url "https://files.pythonhosted.org/packages/22/f5/df4e9027acead3ecc63e50fe1e36aca1523e1719559c499951bb4b53188f/referencing-0.37.0.tar.gz"
    sha256 "44aefc3142c5b842538163acb373e24cce6632bd54bdb01b21ad5863489f50d8"
  end

  resource "regex" do
    url "https://files.pythonhosted.org/packages/07/c4/4f9c38260e34c1c27d95a58e3a9df2e8a5718aa97a9d909e9bedcb134219/regex-2026.12.23.tar.gz"
    sha256 "eb23d2a9bb8380da2fd1020325c225f4d1131e748e965fce793b84b6b002fbbd"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "rfc3161-client" do
    url "https://files.pythonhosted.org/packages/56/53/e2f526fb6957023180c928448e2dd71b03b35038c315aed2d12d9a77c3af/rfc3161_client-1.0.9.tar.gz"
    sha256 "66997415086d2c6e5d57a2d315157b32a9c3f4f1312877ca8eb55e2e0ddf8ce4"
  end

  resource "rfc8785" do
    url "https://files.pythonhosted.org/packages/ef/2f/fa1d2e740c490191b572d33dbca5daa180cb423c24396b856f5886371d8b/rfc8785-0.1.4.tar.gz"
    sha256 "e545841329fe0eee4f6a3b44e7034343100c12b4ec566dc06ca9735681deb4da"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "ruamel-yaml" do
    url "https://files.pythonhosted.org/packages/c7/3b/ebda527b56beb90cb7652cb1c7e4f91f48649fbcd8d2eb2fb6e77cd3329b/ruamel_yaml-0.19.1.tar.gz"
    sha256 "53eb66cd27849eff968ebf8f0bf61f46cdac2da1d1f3576dd4ccee9b25c31993"
  end

  resource "securesystemslib" do
    url "https://files.pythonhosted.org/packages/6c/b7/68ce74b4c3ab753c2de907d035a4102b4510729393184af3c7bdfee04d18/securesystemslib-1.6.0.tar.gz"
    sha256 "b16e07c32bb41174c2ee2fb18f478ebe0d52e0e7c1fb085ce89c990452a35977"
  end

  resource "sigstore" do
    url "https://files.pythonhosted.org/packages/11/10/349d460d275dccade8d5aa29e15290a7febb0c0bdeab8f2cd9d0ee61d9db/sigstore-4.6.0.tar.gz"
    sha256 "dc9a7bd0e35ee381a6f70281f520f858d12b34a997c023f7dec835c0095a5067"
  end

  resource "sigstore-models" do
    url "https://files.pythonhosted.org/packages/c6/ed/5c0ff809f90b19f4e971e17c1ed11f4df60082c6010b32a82054087e91e0/sigstore_models-0.0.6.tar.gz"
    sha256 "c766c09470c2a7e8a4a333c893f07e2001c56a3ff1757b1a246119f53169a849"
  end

  resource "sigstore-rekor-types" do
    url "https://files.pythonhosted.org/packages/b4/54/102e772445c5e849b826fbdcd44eb9ad7b3d10fda17b08964658ec7027dc/sigstore_rekor_types-0.0.18.tar.gz"
    sha256 "19aef25433218ebf9975a1e8b523cc84aaf3cd395ad39a30523b083ea7917ec5"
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
    url "https://files.pythonhosted.org/packages/91/87/250059077b15ef8892c054aa12a5cf4c7dc9e546c5d91bc07ccfb04c6e56/starlette-1.11.2.tar.gz"
    sha256 "1b1fea89bb142be4c71d5f5570ad4f113a418c5909c5bb351a69a041a4cd89dc"
  end

  resource "tiktoken" do
    url "https://files.pythonhosted.org/packages/66/62/167a842aa0429d45f5e797354fd4343a96f6043d67d0513c675c7b8d36e6/tiktoken-0.14.0.tar.gz"
    sha256 "231dec90efcdccf1b565a1416107736f1e09b1a08fe736ef9d6363e626d03874"
  end

  resource "truststore" do
    url "https://files.pythonhosted.org/packages/ee/9f/c5201d42a484c061e528825fc8e2d565f5abd50a4ced6fb7d29c4ec99b2b/truststore-0.10.5.tar.gz"
    sha256 "30d36967ccaded5cbb38d602c433f53600036c79d502f4533a49b60a03bbefcd"
  end

  resource "tuf" do
    url "https://files.pythonhosted.org/packages/9c/dd/52e7390cbac308e6b1cfe6be9bc3a96fe26326d5893cc297a52bb72792a9/tuf-7.0.1.tar.gz"
    sha256 "5ada1db78da3518fa851e28588f4b2249b8662a28ae528f54afa2a1de541fb31"
  end

  resource "tzdata" do
    url "https://files.pythonhosted.org/packages/7a/29/6a1391d31cd00ff9e927215a224a880e1e84e826b64ba80a499e51c074d8/tzdata-2026.6.tar.gz"
    sha256 "85d2cd9c09f81f0bb29db27759fc83af4f1e620efb814f8c5bf8b4cc4feece6d"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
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

    # pass OSPS-LE-03.01, which requires license grant language
    (testpath/"LICENSE").write <<~EOS
      MIT License

      Permission is hereby granted, free of charge, to any person obtaining a copy of this software.
      The software is provided "as is", without warranty of any kind.
    EOS
    touch testpath/"foo.bin" # fail OSPS-QA-05.01, which exercises the dependencies CEL, google-re2, and pendulum
    output = shell_output("#{bin}/darnit audit " \
                          "--framework=openssf-baseline " \
                          "--include=OSPS-LE-03.01,OSPS-QA-05.01 " \
                          "--output=json", 1)
    results = JSON.parse(output)["results"].to_h { |result| result.values_at("id", "status") }
    assert_equal({ "OSPS-LE-03.01" => "PASS", "OSPS-QA-05.01" => "FAIL" }, results)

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
