class Semgrep < Formula
  include Language::Python::Virtualenv

  desc "Easily detect and prevent bugs and anti-patterns in your codebase"
  homepage "https://semgrep.dev"
  # Pull from git tag to get submodules, https://github.com/semgrep/semgrep/issues/10877
  url "https://github.com/semgrep/semgrep.git",
      tag:      "v1.188.0",
      revision: "009c04115dde67c5ebc25d35e19a00507067b7f2"
  license "LGPL-2.1-only"
  head "https://github.com/semgrep/semgrep.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "48f8aca7218368379bcd1f0d5c586e6ef99d648097f2893ffb1f7eba2b145884"
    sha256 cellar: :any, arm64_golden_gate: "feb5ca6cf7e096ce2675449014d9201c74790d1de90fdd02cc82ff0875322ec9"
    sha256 cellar: :any, arm64_tahoe:       "c167359bb93c040069e33b2f8fa5b91e6b144a6fc7b10a5b8140bdd5fcf66246"
    sha256 cellar: :any, arm64_sequoia:     "2956ac93dfcd0373d4aeb448fad52b04b5fd902b2090bfeade3cc063d12427e0"
    sha256               arm64_linux:       "d9ce859d5d102068f8eb7ed5366930f460279e16207cdee915e76d3d6a6c078d"
    sha256               x86_64_linux:      "f7cf73da7b0498cb0ebdc23916e509d94770a8c5ccb801633e500786e3ad439d"
  end

  depends_on "ocaml" => :build
  depends_on "opam" => :build
  depends_on "pkgconf" => :build
  depends_on "certifi" => :no_linkage
  depends_on "cryptography" => :no_linkage
  depends_on "dwarfutils"
  depends_on "gmp"
  depends_on "libev"
  depends_on "pcre2"
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"
  depends_on "rpds-py" => :no_linkage
  depends_on "sqlite"
  depends_on "tree-sitter"
  depends_on "zstd"

  uses_from_macos "rsync" => :build
  uses_from_macos "curl"

  on_linux do
    depends_on "elfutils"
    depends_on "libunwind"
  end

  pypi_packages package_name:     "semgrep",
                exclude_packages: %w[certifi cryptography pydantic rpds-py]

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "boltons" do
    url "https://files.pythonhosted.org/packages/ad/1f/6c0608d86e0fc77c982a2923ece80eef85f091f2332fc13cbce41d70d502/boltons-21.0.0.tar.gz"
    sha256 "65e70a79a731a7fe6e98592ecfb5ccf2115873d01dbc576079874629e5c90f13"
  end

  resource "bracex" do
    url "https://files.pythonhosted.org/packages/66/6f/95a6fcb1c430007cda4122c77aace4541fba297f08e2be791ab235a4c548/bracex-3.2.4.tar.gz"
    sha256 "c1e67eb59f81445dee15b2c588b7c81352b697cfbd6c4931a2943ea6b71eb5ea"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/76/d4/81420972a676e8ffea40450d8c8c92943e7218a78fe9b64359836cc9876b/click-8.4.2.tar.gz"
    sha256 "9a6cea6e60b17ebe0a44c5cc636d94f09bd66142c1cd7d8b4cd731c4917a15f6"
  end

  resource "click-option-group" do
    url "https://files.pythonhosted.org/packages/1d/03/454dafcda21ca579bfa3d3583edd91f283cf6fb7b9a63d00a3212e8e2d4c/click_option_group-0.5.10.tar.gz"
    sha256 "22d6a7d102b4ead6a0b8601d577386d390deae91038662f2bd1d013806184ab7"
  end

  resource "colorama" do
    url "https://files.pythonhosted.org/packages/d8/53/6f443c9a4a8358a93a6792e2acffb9d9d5cb0a5cfd8802644b7b1c9a02e4/colorama-0.4.6.tar.gz"
    sha256 "08695f5cb7ed6e0531a20572697297273c47b8cae5a63ffc6d6ed5c201be6e44"
  end

  resource "exceptiongroup" do
    url "https://files.pythonhosted.org/packages/09/35/2495c4ac46b980e4ca1f6ad6db102322ef3ad2410b79fdde159a4b0f3b92/exceptiongroup-1.2.2.tar.gz"
    sha256 "47c2edf7c6738fafb49fd34290706d1a1a2f4d1c6df275526b62cbb4aa5393cc"
  end

  resource "face" do
    url "https://files.pythonhosted.org/packages/53/fd/f84f0600bd72953d5a322f0dedbd4f900e2cedab718e6b6a093ae2d16aae/face-26.0.1.tar.gz"
    sha256 "8183d94bc248baaea855a9f8445f97a22a9988908e60abddccc6e251da77c4c6"
  end

  resource "glom" do
    url "https://files.pythonhosted.org/packages/78/74/8387f95565ba7c30cd152a585b275ebb9a834d1d32782425c5d2fe0a102c/glom-25.12.0.tar.gz"
    sha256 "1ae7da88be3693df40ad27bdf57a765a55c075c86c971bcddd67927403eb0069"
  end

  resource "googleapis-common-protos" do
    url "https://files.pythonhosted.org/packages/62/b6/bc095b23a3e0d978e75c8c18cabe4c11f791837410670e4486f0d539bfba/googleapis_common_protos-1.76.0.tar.gz"
    sha256 "71db0e44a1d4c2dd024ebad44ca67129cc1e2892e4861df466764749d5ef8642"
  end

  resource "h11" do
    url "https://files.pythonhosted.org/packages/01/ee/02a2c011bdab74c6fb3c75474d40b3052059d95df7e73351460c8588d963/h11-0.16.0.tar.gz"
    sha256 "4e35b956cf45792e4caa5885e69fba00bdbc6ffafbfa020300e549b208ee5ff1"
  end

  resource "httpcore" do
    url "https://files.pythonhosted.org/packages/06/94/82699a10bca87a5556c9c59b5963f2d039dbd239f25bc2a63907a05a14cb/httpcore-1.0.9.tar.gz"
    sha256 "6e34463af53fd2ab5d807f399a9b45ea31c3dfa2276f15a2c3f00afff6e176e8"
  end

  resource "httpx" do
    url "https://files.pythonhosted.org/packages/9a/d5/b4d2c4d397b7c0222635cd069098f232fb5cba31f6749e77b339e263b52c/httpx-0.29.0.tar.gz"
    sha256 "700928ee6c1f4213795e67c47eba8f8553639069fea89199f71d654e38edc593"
  end

  resource "httpx-sse" do
    url "https://files.pythonhosted.org/packages/0f/4c/751061ffa58615a32c31b2d82e8482be8dd4a89154f003147acee90f2be9/httpx_sse-0.4.3.tar.gz"
    sha256 "9b1ed0127459a66014aec3c56bebd93da3c1bc8bb6618c8082039a44889a755d"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f5/08/8eea9d4b8302028f3abb2c0813953f7aec26d33b7a8960ed760e65ff29fa/idna-3.20.tar.gz"
    sha256 "a7db850025b95ded1eae8a46181a1a6c56c92c96f0e2b005d9ff8dc0210cab44"
  end

  resource "jsonschema" do
    url "https://files.pythonhosted.org/packages/74/69/f7185de793a29082a9f3c7728268ffb31cb5095131a9c139a74078e27336/jsonschema-4.25.1.tar.gz"
    sha256 "e4a9655ce0da0c0b67a085847e00a3a51449e1157f4f75e9fb5aa545e122eb85"
  end

  resource "jsonschema-specifications" do
    url "https://files.pythonhosted.org/packages/19/74/a633ee74eb36c44aa6d1095e7cc5569bebf04342ee146178e2d36600708b/jsonschema_specifications-2025.9.1.tar.gz"
    sha256 "b540987f239e745613c7a9176f3edb72b832a4ac465cf02712288397832b5e8d"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/16/fc/cee2c45553c9a9bf77d8b0c391560c556d7ed756b1f0bb35eb5d48db09ea/markdown_it_py-4.3.0.tar.gz"
    sha256 "91a58fa5b72c71a40cf7177250fd767480d7a2bb3ac426ccfb76fb90305fdaaa"
  end

  resource "mcp" do
    url "https://files.pythonhosted.org/packages/30/d3/f9acc21dfc886e4f78e2add1a47db46ce16884346afde53f8a064c02c891/mcp-1.29.0.tar.gz"
    sha256 "52d01f334de1868cc3bb2d6604931126a67631f99a6c5d3b82ba47290315ec36"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "opentelemetry-api" do
    url "https://files.pythonhosted.org/packages/c1/6f/232335085d0f5b1fd61fcbae1099a2d433ac4d0e5ab5f8423a1a9861a8d8/opentelemetry_api-1.45.3.tar.gz"
    sha256 "3b8b2769fffe5118a310c93639da9c02cbbcfde488866c721b0e7bc0d67a4ab5"
  end

  resource "opentelemetry-exporter-http-transport" do
    url "https://files.pythonhosted.org/packages/6d/82/be8b655d5eab8c0a221ec1d6609709b4805f731715b40a31ed408bad3725/opentelemetry_exporter_http_transport-0.66b3.tar.gz"
    sha256 "1db30107f4d09d3bec11b00136f476123b4905ae4a7dc2aa2e20c1c30270c67f"
  end

  resource "opentelemetry-exporter-otlp-common" do
    url "https://files.pythonhosted.org/packages/84/90/20bf0798a0b94cd5d0d8a118708c13516062d8063a6ae1e6457cc53a5136/opentelemetry_exporter_otlp_common-0.66b3.tar.gz"
    sha256 "c63d3f4a7721c7df7753437ff85d8ea17d30e3b3274e15292dee99caa70531b1"
  end

  resource "opentelemetry-exporter-otlp-proto-common" do
    url "https://files.pythonhosted.org/packages/66/e2/27db5595d1592b44cca9d3390d8ff2f13623dafd1f5699280de65ab4a866/opentelemetry_exporter_otlp_proto_common-1.45.3.tar.gz"
    sha256 "5ddb45dd134ed63078f04f687de87959d20f8933248530f607b5e2d6fc6530c7"
  end

  resource "opentelemetry-exporter-otlp-proto-http" do
    url "https://files.pythonhosted.org/packages/c5/b7/7faeef67a788520ff783ba10c02d405f84df4737fde3281ca35f3a08f364/opentelemetry_exporter_otlp_proto_http-1.45.3.tar.gz"
    sha256 "d1d2a4eacd8c68de8c884ec90c6980e69c8dd206b9bf0c82356adee47e26f936"
  end

  resource "opentelemetry-instrumentation" do
    url "https://files.pythonhosted.org/packages/51/15/87dd11c84ef825a5def064c13dcd1c33bfc17f63411c12183c939700b03e/opentelemetry_instrumentation-0.66b3.tar.gz"
    sha256 "1b180c16b783b9ad0ffbe95f5a31867df3a2957d4b79b7128e152b6fd31fff87"
  end

  resource "opentelemetry-instrumentation-logging" do
    url "https://files.pythonhosted.org/packages/11/a7/49fe21b1d5d5165b2acf187cb55da14df9a5f9604dea2a5ff217eb6a230c/opentelemetry_instrumentation_logging-0.66b3.tar.gz"
    sha256 "d57b5bf6736f64ffe517647cba93be9d2e76b88178395e375fa887c903bbe78d"
  end

  resource "opentelemetry-instrumentation-requests" do
    url "https://files.pythonhosted.org/packages/56/6d/f7f477b931ac6e81fd3d19021f192189f005d7c120a5ea60470f9ca928c4/opentelemetry_instrumentation_requests-0.66b3.tar.gz"
    sha256 "c1dd855258154330f40fbe75112ede14eab30c8ecaace5c582928984ba21398e"
  end

  resource "opentelemetry-instrumentation-threading" do
    url "https://files.pythonhosted.org/packages/17/e2/4c11d44543b0aa1e6e7a744294190bc65ad056955138a462f7ac884193d8/opentelemetry_instrumentation_threading-0.66b3.tar.gz"
    sha256 "8046e6d8cf8e7d2fce6589428380594e5d371484990cca68653b336a840ee512"
  end

  resource "opentelemetry-proto" do
    url "https://files.pythonhosted.org/packages/74/9c/f96bc1249dbdeaed15775ce793293b6849d46fe0b361ee100fae8e163eef/opentelemetry_proto-1.45.3.tar.gz"
    sha256 "5dcb9235a521ad06cdcf0931aa4c2bd51e620967925b567311a92180b79c9b49"
  end

  resource "opentelemetry-sdk" do
    url "https://files.pythonhosted.org/packages/66/32/64ec6a9efb1a4ddfc66b6029df2f88fd3801bd87cd0d8b2600575f8880fe/opentelemetry_sdk-1.45.3.tar.gz"
    sha256 "59c446f0e5468b6b009abc6b256514a19fab8f1e57c876b21f7576392979c37e"
  end

  resource "opentelemetry-semantic-conventions" do
    url "https://files.pythonhosted.org/packages/d2/ff/08876dfc061b409df59330f31bdb1e22d274d75507ef29f0b2c867297ba9/opentelemetry_semantic_conventions-0.66b3.tar.gz"
    sha256 "4577d01d9310ac84eba75eee1a5d8ed8ba98c5381606b5eed8d463a095971fb1"
  end

  resource "opentelemetry-util-http" do
    url "https://files.pythonhosted.org/packages/4e/ef/5d5f6ba006c76853b38c4f64ae2aee8944895bdccd12407dde4e6e631757/opentelemetry_util_http-0.66b3.tar.gz"
    sha256 "c5ae22cea7c05784cd903b2fabc51e8b2c7d7dea96dc5c1def8976e42d3d1326"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "peewee" do
    url "https://files.pythonhosted.org/packages/88/b0/79462b42e89764998756e0557f2b58a15610a5b4512fbbcccae58fba7237/peewee-3.19.0.tar.gz"
    sha256 "f88292a6f0d7b906cb26bca9c8599b8f4d8920ebd36124400d0cbaaaf915511f"
  end

  resource "protobuf" do
    url "https://files.pythonhosted.org/packages/d9/89/5b8517baa72f84a67b8a307ba953c91057af618bf40bf676f3c03551f8f0/protobuf-7.36.2.tar.gz"
    sha256 "497d0463ff3316681da6c0b9e8d06cb465d61abce00b613ab42226175644d1bb"
  end

  resource "pydantic-settings" do
    url "https://files.pythonhosted.org/packages/59/28/227c843eedd29bd78e132e5aafa420d83154b10465c312f9c21ff2eaf77d/pydantic_settings-2.16.3.tar.gz"
    sha256 "10e36f616623ebb586c05ca3d3cd22927146869db413d4f14c20c514442a1337"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  resource "pyjwt" do
    url "https://files.pythonhosted.org/packages/43/ea/5194e52748b0da83d71e082d75496eaec6e58f419f5e184786ded517e6a9/pyjwt-2.15.1.tar.gz"
    sha256 "4f259e80cdfb6b3fc18a7de51fd1ef9ec79652f25019bae68975ca2468a34df8"
  end

  resource "python-dotenv" do
    url "https://files.pythonhosted.org/packages/74/26/2fbeedb218a787a5eea551c7532cac4e009f83d689dd2faa0d0353473f86/python_dotenv-1.2.4.tar.gz"
    sha256 "f0d53e69935a851c0dcc78f3ab7aaccd8cabef0b92382b576b824212902873c0"
  end

  resource "python-multipart" do
    url "https://files.pythonhosted.org/packages/7e/c0/c753d487a83d873f6946cee6cbc26cea3fe59a476ad0de99a14938a2fbd8/python_multipart-0.0.34.tar.gz"
    sha256 "b998ae90ca6e1e363261ce2e0e230281b8af53867b757970abd69ee9edcd843a"
  end

  resource "referencing" do
    url "https://files.pythonhosted.org/packages/22/f5/df4e9027acead3ecc63e50fe1e36aca1523e1719559c499951bb4b53188f/referencing-0.37.0.tar.gz"
    sha256 "44aefc3142c5b842538163acb373e24cce6632bd54bdb01b21ad5863489f50d8"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "ruamel-yaml" do
    url "https://files.pythonhosted.org/packages/c7/3b/ebda527b56beb90cb7652cb1c7e4f91f48649fbcd8d2eb2fb6e77cd3329b/ruamel_yaml-0.19.1.tar.gz"
    sha256 "53eb66cd27849eff968ebf8f0bf61f46cdac2da1d1f3576dd4ccee9b25c31993"
  end

  resource "semantic-version" do
    url "https://files.pythonhosted.org/packages/7d/31/f2289ce78b9b473d582568c234e104d2a342fd658cc288a7553d83bb8595/semantic_version-2.10.0.tar.gz"
    sha256 "bdabb6d336998cbb378d4b9db3a4b56a1e3235701dc05ea2690d9a997ed5041c"
  end

  resource "sse-starlette" do
    url "https://files.pythonhosted.org/packages/12/c0/eb8c9eec5c0e29ce2a1c4d4654ddfb06c77b52b4db63ab40226198456be6/sse_starlette-3.7.1.tar.gz"
    sha256 "9a8256e3e80a0fdc8d1dec14f2bb0b3f304c99f23a6d4d26c61ff50145761597"
  end

  resource "starlette" do
    url "https://files.pythonhosted.org/packages/48/bb/3d8757f21e9a53d9035c9eb039a777047139a16bfdbedfc7a58241c3d914/starlette-1.10.0.tar.gz"
    sha256 "b8399098d4c1e3522734f7235dc79b1fc967f96cf139c81e0fa30479e0685f9b"
  end

  resource "structlog" do
    url "https://files.pythonhosted.org/packages/5e/89/b4a0bcfdf4f71a3dea31379f095929613d7e4528a0996bca6aa964cd0dca/structlog-26.1.0.tar.gz"
    sha256 "f63a716cbd1b1291cf7661de7794b455acfa4c43c5bcf1630e6ad5ddc1adb3b7"
  end

  resource "tomli" do
    url "https://files.pythonhosted.org/packages/22/de/48c59722572767841493b26183a0d1cc411d54fd759c5607c4590b6563a6/tomli-2.4.1.tar.gz"
    sha256 "7c7e1a961a0b2f2472c1ac5b69affa0ae1132c39adcb67aba98568702b9cc23f"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/e3/05/b17359e1cefb4f909b5e40b1b90a496d987258916dbbf88e842c729f510e/urllib3-2.8.0.tar.gz"
    sha256 "63bf2ead4c879426ebf22ef2a781eeb4aa3b4ae798a0435506f8687fd5bb9b63"
  end

  resource "uvicorn" do
    url "https://files.pythonhosted.org/packages/60/32/ed1b49f4eca183639f1048bc48494c8e24386c865dce1357cd108d5871ea/uvicorn-0.55.0.tar.gz"
    sha256 "b65ae5f0f30cdcbc26a104b93d7d19723aa5f46fec3915a6c247d5795449331c"
  end

  resource "wcmatch" do
    url "https://files.pythonhosted.org/packages/ea/c4/55e0d36da61d7b8b2a49fd273e6b296fd5e8471c72ebbe438635d1af3968/wcmatch-8.5.2.tar.gz"
    sha256 "a70222b86dea82fb382dd87b73278c10756c138bd6f8f714e2183128887b9eb2"
  end

  resource "wrapt" do
    url "https://files.pythonhosted.org/packages/9c/b0/f752d19e1e83ab8bd64aeccfde32ff086aee3ef08520f7340b69a8d0a4d2/wrapt-2.5.2.tar.gz"
    sha256 "551cb49e88b3722faad780303833bc4fa70685fb1773270fb98b40d39d9fddbf"
  end

  # Due to the popularity of Semgrep, we provide an exception to bundle a copy of
  # EOL `pcre` until the upstream has completely migrated to `pcre2`. This allows
  # us to deprecate the `pcre` formula and avoid unwanted usage in core formulae.
  resource "pcre" do
    url "https://downloads.sourceforge.net/project/pcre/pcre/8.45/pcre-8.45.tar.bz2"
    mirror "https://www.mirrorservice.org/sites/ftp.exim.org/pub/pcre/pcre-8.45.tar.bz2"
    sha256 "4dae6fdcd2bb0bb6c37b5f97c33c2be954da743985369cddac3546e3218bffb8"

    livecheck do
      skip "PCRE was declared end of life in 2021-06"
    end

    # Fix -flat_namespace being used on Big Sur and later.
    patch do
      file "Patches/libtool/configure-big_sur.diff"
      type :unofficial
    end
  end

  # Fix semgrep-core crash on Linux with Python 3.15, where `RLIM_INFINITY` became a huge positive value
  patch do
    url "https://github.com/daeho-ro/semgrep/commit/b111bda71b66813dc44741ba9c85c17e1c1f30d9.patch?full_index=1"
    sha256 "27a2d4120e40d518ad3f267d7357c74410e6a91e4c99718879be2b0edcc3eeb5"
    type :unofficial
    resolves "https://github.com/semgrep/semgrep/issues/11979"
  end

  def install
    resource("pcre").stage do
      # Only need to build 8 bit static library (libpcre.a)
      args = %w[--disable-shared --disable-cpp --enable-unicode-properties --with-pic]
      args << "--enable-jit" if OS.mac? && !Hardware::CPU.arm?

      system "./configure", *args, *std_configure_args(prefix: buildpath/"pcre")
      system "make", "install"
      ENV.prepend_path "PKG_CONFIG_PATH", buildpath/"pcre/lib/pkgconfig"
    end

    # Ensure dynamic linkage to our libraries
    inreplace "src/main/flags.sh" do |s|
      s.gsub!("$(brew --prefix libev)/lib/libev.a", formula_opt_lib("libev")/shared_library("libev"))
      s.gsub!("$(brew --prefix zstd)/lib/libzstd.a", formula_opt_lib("zstd")/shared_library("libzstd"))
      s.gsub!("$(pkg-config gmp --variable libdir)/libgmp.a", formula_opt_lib("gmp")/shared_library("libgmp"))
      s.gsub!(
        "$(pkg-config tree-sitter --variable libdir)/libtree-sitter.a",
        formula_opt_lib("tree-sitter")/shared_library("libtree-sitter"),
      )
      s.gsub!(
        "$(pkg-config libpcre2-8 --variable libdir)/libpcre2-8.a",
        formula_opt_lib("pcre2")/shared_library("libpcre2-8"),
      )
      s.gsub!(
        '"$(brew --prefix dwarfutils)/lib/libdwarf.a"',
        formula_opt_lib("dwarfutils")/shared_library("libdwarf"),
      )
    end

    ENV.deparallelize
    ENV["OPAMROOT"] = buildpath/".opam"
    # `--no-depexts` prevents opam from attempting to automatically search for
    # and install system dependencies using the os-native package manager.
    # On Linux, this leads to confusing and inaccurate `Missing dependency`
    # errors due to querying `apt`. See:
    #   https://github.com/Homebrew/homebrew-core/pull/82693
    #   https://github.com/Homebrew/homebrew-core/pull/176636
    #   https://github.com/ocaml/opam/pull/4548
    ENV["OPAMNODEPEXTS"] = ENV["OPAMYES"] = "1"
    # Set library path so opam + lwt can find libev
    ENV["LIBRARY_PATH"] = "#{HOMEBREW_PREFIX}/lib"
    # Opam's solver times out when it is set to the default of 60.0
    # See: https://github.com/Homebrew/homebrew-core/pull/191306
    ENV["OPAMSOLVERTIMEOUT"] = "1200"

    system "opam", "init", "--no-setup", "--disable-sandboxing"
    ENV.deparallelize { system "opam", "switch", "create", "ocaml-base-compiler.5.3.0" }

    # We can't use `make install-deps-for-semgrep-core` directly because it runs
    # `./scripts/build-static-libcurl.sh` and pins a forked OCaml compiler.
    # Instead, we manually replicate its steps:
    # 1. Install opam dependencies (taken from the --deps-only invocation in the
    # Semgrep Makefile's `install-opam-deps` target)
    system "opam", "update", "-y"
    ENV["LWT_DISCOVER_ARGUMENTS"] = "--use-libev true"
    system "opam", "install", "--locked", "--update-invariant",
           "--confirm-level=unsafe-yes", "-y", "--deps-only",
           "./semgrep.opam", "./dev/required.opam"

    # 2. Finally build semgrep-core using the usual Makefile targets, skipping
    # `tree-sitter-runtime` so it links Homebrew's tree-sitter instead of downloading one
    system "opam", "exec", "--", "make", "-o", "tree-sitter-runtime", "core",
           "TREESITTER_OUT=#{formula_opt_prefix("tree-sitter")}"
    system "opam", "exec", "--", "make", "copy-core-for-cli"

    bin.install "_build/install/default/bin/semgrep-core"

    ENV["SEMGREP_SKIP_BIN"] = "1"
    venv = virtualenv_create(libexec, python3)
    venv.pip_install resources.reject { |r| r.name == "pcre" }
    venv.pip_install_and_link buildpath/"cli"
  end

  test do
    system bin/"semgrep", "--help"
    (testpath/"script.py").write <<~PYTHON
      def silly_eq(a, b):
        return a + b == a + b
    PYTHON

    output = shell_output("#{bin}/semgrep script.py -l python -e '$X == $X'")
    assert_match "a + b == a + b", output

    (testpath/"script.ts").write <<~TYPESCRIPT
      function test_equal() {
        a = 1;
        b = 2;
        //ERROR: match
        if (a + b == a + b)
            return 1;
        return 0;
      }
    TYPESCRIPT

    output = shell_output("#{bin}/semgrep script.ts -l ts -e '$X == $X'")
    assert_match "a + b == a + b", output
  end
end
