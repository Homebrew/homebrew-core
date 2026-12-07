class PydanticAiPax < Formula
  include Language::Python::Virtualenv

  desc "Capability-aware terminal client for Pydantic AI agents"
  homepage "https://pydantic.dev/docs/ai/pax/"
  url "https://files.pythonhosted.org/packages/18/38/9255be6f1b0d12a729ba81336375e1254de8cc331556ff5613aa6c86e1c7/pydantic_ai_pax-0.79.0.tar.gz"
  sha256 "826c05590f67253a40d9622e104f9650a37b4d22cb483bd13541443b7a81f4dc"
  license "MIT"

  bottle do
    manifest_sha256 "4b85a82bc38efb648d6a66b340dfd9452f56e49decffc9bb518509c9f6988c5c"
    sha256 cellar: :any, arm64_golden_gate: "ac4c522975e4d6b360ac008c45e54ba8cd096835eca97e7553eb0cce80e752d0"
    sha256 cellar: :any, arm64_tahoe:       "5694f80eb76e5087ef01a604ef271e14e4cf2ea9b59db2a3038b6c673837822e"
    sha256 cellar: :any, arm64_sequoia:     "f20b84c4c54b9a53a56bf34fa9177e3a18ca5b569d0969cff9deea272cd66393"
    sha256 cellar: :any, arm64_linux:       "64329bd27340522247167afeddd74452fca63696a6a48e84b36f61ec8357733a"
    sha256 cellar: :any, x86_64_linux:      "f9030b4c6ba7f1822a8a56e98d824e7aa4c563a53c23ec63ea4436792395ea13"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "certifi" => :no_linkage
  depends_on "cryptography" => :no_linkage
  depends_on "libyaml"
  depends_on "pillow" => :no_linkage
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"
  depends_on "ripgrep"
  depends_on "rpds-py" => :no_linkage

  on_linux do
    depends_on "openssl@4"
  end

  pypi_packages exclude_packages: %w[certifi cryptography logfire-cli pillow pydantic ripgrep rpds-py],
                extra_packages:   %w[jeepney secretstorage]

  resource "agent-client-protocol" do
    url "https://files.pythonhosted.org/packages/ae/a3/0af4ac4cdb943d0daffd214c02dc5f79596d71d1db40248ee4d54ac596b2/agent_client_protocol-0.11.1.tar.gz"
    sha256 "96b02a94de53e05ec20f64cedd1b83744b64f3f94dd2b82ae5d0af88388239ea"
  end

  resource "aiofile" do
    url "https://files.pythonhosted.org/packages/14/31/edb06aabd8f8f0b56d659f30800795f40b93cba96be946ce179f6931e3a5/aiofile-3.12.3.tar.gz"
    sha256 "caa6aa746b5e47e2165f7abd741b6415e49cf4d44fddc0f61844612cc3924d41"
  end

  resource "annotated-doc" do
    url "https://files.pythonhosted.org/packages/0b/7d/bdbf3062e5dae31da8b3de1e3269110beb93d268df4a7f6d22b167c6cee0/annotated_doc-0.0.7.tar.gz"
    sha256 "0a30ef8f5322a4173720ae6712dc9a5e58f5a19868f3f167b4b5778db066c2b5"
  end

  resource "anthropic" do
    url "https://files.pythonhosted.org/packages/c6/66/8f44d58654a75742db49a98c469d6faf33b48d67686a7d3f878af6ba90b8/anthropic-2.17.0.tar.gz"
    sha256 "1be6bc44c4eca7e439432737e4af5c7a2d4935c5ebbf7b24cb75560c238a5934"
  end

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "authlib" do
    url "https://files.pythonhosted.org/packages/fe/90/66bac4268b50e1c8add4ee9a3173aaf978d211c882db059feaa3cb3d7f3b/authlib-1.9.11.tar.gz"
    sha256 "be5949a75d1b6c561098f2d4c79bba58ccfd162efdf94848331378c75de99636"
  end

  resource "beartype" do
    url "https://files.pythonhosted.org/packages/79/34/c0cfdaee9c796c8381439fed0fcab62810753b8b0adb1ec88fa7f41eaa5d/beartype-0.23.1.tar.gz"
    sha256 "8b805f246b32931c74f2b321ea0939fe5bb2ff43c12a3eff19cc4c854b832e1d"
  end

  resource "cachetools" do
    url "https://files.pythonhosted.org/packages/70/8f/a366660659cbbb76e9667021694495a74d4078074320cd6d757aeaa79fa2/cachetools-8.0.5.tar.gz"
    sha256 "cc2dbc2ee6c37e275b479eb2d3600582ac084a2018c19d2365be32f039264300"
  end

  resource "caio" do
    url "https://files.pythonhosted.org/packages/66/66/a36d1367bd5ef70b6b97b2fb502f682106555e9e49e229f35c0a49d154d5/caio-0.12.10.tar.gz"
    sha256 "5cecc44c04d5c6291d98b61bdba999f49a7e58dff2d782b4bb0642dc6f7ecf58"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "distro" do
    url "https://files.pythonhosted.org/packages/fc/f8/98eea607f65de6527f8a2e8885fc8015d3e6f5775df186e443e0964a11c3/distro-1.9.0.tar.gz"
    sha256 "2fa77c6fd8940f116ee1d6b94a2f90b13b5ea8d019b98bc8bafdcabcdd9bdbed"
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

  resource "exceptiongroup" do
    url "https://files.pythonhosted.org/packages/85/ac/f882fe3234606340c8729372da0fb98c634b97a560c9d375d9afea21496b/exceptiongroup-1.3.2.tar.gz"
    sha256 "ca82e69f0cb535fbde934885744b67669a3efddd50fe7bc00d3398839fcaddec"
  end

  resource "executing" do
    url "https://files.pythonhosted.org/packages/52/92/8a611141e42930c0f194f7504063ab87dfe970cf1a5af28e7703df448734/executing-2.3.0.tar.gz"
    sha256 "15919cb5d667e5cb4e099511971d00d659573fff2dd5c4e6cd8b71636c7858d2"
  end

  resource "fastapi" do
    url "https://files.pythonhosted.org/packages/a4/c9/de721ad29209ed50c8a364d119462c02ff49e53c9116f31586f2b8443766/fastapi-0.165.2.tar.gz"
    sha256 "ffafd88c235d7b710f37f4192ad1cb66ec893ca58dc4af7df7d40914ea703f16"
  end

  resource "fastmcp-slim" do
    url "https://files.pythonhosted.org/packages/66/ae/bedf2135793da694fabce6732d2ae7ca39182c70f6b07ca293260a7d132e/fastmcp_slim-4.2.5.tar.gz"
    sha256 "bcb07c8f81c223c102da1e6c74dcc547fa1e753b90d5441ead8161cd2d25bd97"
  end

  resource "genai-prices" do
    url "https://files.pythonhosted.org/packages/7f/ff/cb9d1191d6e24e854cc61e752f53f30613895c6d5a312712808694331fce/genai_prices-0.3.0.tar.gz"
    sha256 "3ddd90d9bbccc0afd190eccc95056a872005d3b3544ecd2f4f278ee0859867f6"
  end

  resource "google-auth" do
    url "https://files.pythonhosted.org/packages/9d/70/964bb90b36c51c8f42f5a404c23ccf9644b963ad72412f7fa1750d899fb4/google_auth-2.63.3.tar.gz"
    sha256 "88963208be0f9c55f54dd7901cbad9c99665be28ef8876a943a8fbaa4e540a4c"
  end

  resource "google-genai" do
    url "https://files.pythonhosted.org/packages/22/89/4621aee9cb183efa5b8a187f0e315c49fddcfb8cd7f238b4a3bf4946dcd0/google_genai-2.34.0.tar.gz"
    sha256 "8e182cf3f73384167b96861cf0aef5102b5070f2db1ea11002879e913806ef37"
  end

  resource "googleapis-common-protos" do
    url "https://files.pythonhosted.org/packages/62/b6/bc095b23a3e0d978e75c8c18cabe4c11f791837410670e4486f0d539bfba/googleapis_common_protos-1.76.0.tar.gz"
    sha256 "71db0e44a1d4c2dd024ebad44ca67129cc1e2892e4861df466764749d5ef8642"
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
    url "https://files.pythonhosted.org/packages/05/38/48d4836fd8711f0ab56f33a4018dcd1a3bea4ba783780c8750f4c2ecbd62/httpcore2-2.18.0.tar.gz"
    sha256 "b1214ec379c7f96d8c7c587fb4d7fe13489c399899705c2f2d99a1a1051d3e18"
  end

  resource "httpx" do
    url "https://files.pythonhosted.org/packages/9a/d5/b4d2c4d397b7c0222635cd069098f232fb5cba31f6749e77b339e263b52c/httpx-0.29.0.tar.gz"
    sha256 "700928ee6c1f4213795e67c47eba8f8553639069fea89199f71d654e38edc593"
  end

  resource "httpx2" do
    url "https://files.pythonhosted.org/packages/4b/4d/9ed9d75337432185bb42e00b615ad6054db6a9e09157533cce0cc71ce824/httpx2-2.18.0.tar.gz"
    sha256 "a979cb9e0b67d5de238b5abb039f5342c2501fd2d09772843947ebe7bc699601"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/7b/f2/49de8a3ad60ecb57466235a74f9446cf644604ae187b9d8bde736ba95a62/idna-3.21.tar.gz"
    sha256 "13c8b14853c5c336eaab526f3390817e9c8fcd8fa175abdd1a7480a5c94f99cb"
  end

  resource "jaraco-classes" do
    url "https://files.pythonhosted.org/packages/06/c0/ed4a27bc5571b99e3cff68f8a9fa5b56ff7df1c2251cc715a652ddd26402/jaraco.classes-3.4.0.tar.gz"
    sha256 "47a024b51d0239c0dd8c8540c6c7f484be3b8fcf0b2d85c13825780d3b3f3acd"
  end

  resource "jaraco-context" do
    url "https://files.pythonhosted.org/packages/af/50/4763cd07e722bb6285316d390a164bc7e479db9d90daa769f22578f698b4/jaraco_context-6.1.2.tar.gz"
    sha256 "f1a6c9d391e661cc5b8d39861ff077a7dc24dc23833ccee564b234b81c82dfe3"
  end

  resource "jaraco-functools" do
    url "https://files.pythonhosted.org/packages/6c/1f/c23395957d41ccf27c4e535c3d334c4051e5395b3752057ba4cbaec35c56/jaraco_functools-4.6.0.tar.gz"
    sha256 "880c577ec9720b3a052d5bc611fb9f2269b3d87902ef42440df443b88e443280"
  end

  resource "jeepney" do
    url "https://files.pythonhosted.org/packages/7b/6f/357efd7602486741aa73ffc0617fb310a29b588ed0fd69c2399acbb85b0c/jeepney-0.9.0.tar.gz"
    sha256 "cf0e9e845622b81e4a28df94c40345400256ec608d0e55bb8a3feaa9163f5732"
  end

  resource "jiter" do
    url "https://files.pythonhosted.org/packages/67/de/8dfd06a2153d8ab6a83a8ca8f8ae3ff860ce2fe324ee6a5d05294b621c2a/jiter-0.19.0.tar.gz"
    sha256 "ba3064f8be276d7cfb83c2fb85c858be533da2c2f80f9b048c3781b45a57a195"
  end

  resource "joserfc" do
    url "https://files.pythonhosted.org/packages/74/31/5c3f27e82c92a7bbe1f028033ff19e0251540395c9be244c01a50de42bdb/joserfc-1.8.0.tar.gz"
    sha256 "cbf03cb2c6db8cc5289f1ef8718842e53dba244b4c0de5fefa0c0eaee4bde8db"
  end

  resource "json-repair" do
    url "https://files.pythonhosted.org/packages/a1/9c/1128b9589faeeafe8781d681b41e48cd50bec29f55be83f6ac735aa98db7/json_repair-0.64.10.tar.gz"
    sha256 "5ecac863042edc067673a6d94f900c8f52840346107068e5f03422c84ce1666d"
  end

  resource "jsonschema" do
    url "https://files.pythonhosted.org/packages/b3/fc/e067678238fa451312d4c62bf6e6cf5ec56375422aee02f9cb5f909b3047/jsonschema-4.26.0.tar.gz"
    sha256 "0c26707e2efad8aa1bfc5b7ce170f3fccc2e4918ff85989ba9ffa9facb2be326"
  end

  resource "jsonschema-specifications" do
    url "https://files.pythonhosted.org/packages/19/74/a633ee74eb36c44aa6d1095e7cc5569bebf04342ee146178e2d36600708b/jsonschema_specifications-2025.9.1.tar.gz"
    sha256 "b540987f239e745613c7a9176f3edb72b832a4ac465cf02712288397832b5e8d"
  end

  resource "keyring" do
    url "https://files.pythonhosted.org/packages/43/4b/674af6ef2f97d56f0ab5153bf0bfa28ccb6c3ed4d1babf4305449668807b/keyring-25.7.0.tar.gz"
    sha256 "fe01bd85eb3f8fb3dd0405defdeac9a5b4f6f0439edbb3149577f244a2e8245b"
  end

  resource "logfire" do
    url "https://files.pythonhosted.org/packages/d3/25/4573eacf6389bd62b2dbd20a030d408d6a987f8c5fde0516a54968f8eb76/logfire-6.2.0.tar.gz"
    sha256 "ac8a8cbd218e9d9d4e8d63aa4478c4c1bd5e2c578e1ab13be8c5c427a2e5fa27"
  end

  resource "logfire-api" do
    url "https://files.pythonhosted.org/packages/a5/96/f88ca441df428d281080c4840afe4817c443c3bb59486b79daa3c1e8575d/logfire_api-6.2.0.tar.gz"
    sha256 "f4583a9c818fc4638a53d43c2de8f8850eeac897272db674548db14775db97ea"
  end

  resource "logfire-sdk" do
    url "https://files.pythonhosted.org/packages/8b/b9/4d9beb0b348e27526ec25d65d55fbd30b5a869f7b0f5dcc281ea1fcdb1c8/logfire_sdk-6.2.0.tar.gz"
    sha256 "b05676e5a81ba7196d5cb919f19b53531642887669b4928ded61e4e4e0504ee4"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/16/fc/cee2c45553c9a9bf77d8b0c391560c556d7ed756b1f0bb35eb5d48db09ea/markdown_it_py-4.3.0.tar.gz"
    sha256 "91a58fa5b72c71a40cf7177250fd767480d7a2bb3ac426ccfb76fb90305fdaaa"
  end

  resource "mcp" do
    url "https://files.pythonhosted.org/packages/9d/8d/e0d339616f4810e9051d4aba6887afab289ab1f81875fe908b606cdfd0e3/mcp-2.3.0.tar.gz"
    sha256 "8b147a50441cf059dc88c684e0aeed3687f0aa0f39c6cde7b90330effd2b34d8"
  end

  resource "mcp-types" do
    url "https://files.pythonhosted.org/packages/9e/2d/7c251e34207f6c51000312fc8839111ac45cfe02023f90b44e7f1051dd8e/mcp_types-2.3.0.tar.gz"
    sha256 "d1e46549edb35ee19a94940fcee6d1addd7e589ab7ea92dda83f5d84781fc362"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "more-itertools" do
    url "https://files.pythonhosted.org/packages/52/b8/c63995bebbb9ac9c059350e0fb8c82c2420c85aeca7d34e40aecf3df9281/more_itertools-11.2.1.tar.gz"
    sha256 "cbf08fd0af284dc69718b9b76a8e6203df624d70209ea511e4219d350c856f63"
  end

  resource "openai" do
    url "https://files.pythonhosted.org/packages/42/9e/ac0fb106ab2f026b93b93b562994e74b98a5bc033314206d19a92d0ba84d/openai-3.65.0.tar.gz"
    sha256 "aa1549ac5fca834d2dce3d03974d11d4592b683dc458fb7a122806cc0d466144"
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

  resource "opentelemetry-instrumentation-httpx" do
    url "https://files.pythonhosted.org/packages/b2/23/7d9b26fdd0e51598d1f5430d0e219a8b5d2c3a65aa530f83a24c18fc655e/opentelemetry_instrumentation_httpx-0.66b3.tar.gz"
    sha256 "4927fa374401814395c07433abd77cf85c16fe3f699003efee438161e1412393"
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

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/d6/96/549558270586699a271a18b1111482dc3fc39baa0ef61d183e230d2c961d/platformdirs-4.14.9.tar.gz"
    sha256 "c6b188e03ffd4dfe1bf8c4bcb47cd94711af244a9852dbff60297bd753684d5d"
  end

  resource "prompt-toolkit" do
    url "https://files.pythonhosted.org/packages/7d/ea/39b988c938f75cb75d7045b5c69f8bfed47ee2152c8837fb403de29d6fb8/prompt_toolkit-3.0.53.tar.gz"
    sha256 "9ec8a0ad96d5c56148b3f914aa79c1564c3fde5d2e6b876e7bc327e353cf8fa6"
  end

  resource "protobuf" do
    url "https://files.pythonhosted.org/packages/d9/89/5b8517baa72f84a67b8a307ba953c91057af618bf40bf676f3c03551f8f0/protobuf-7.36.2.tar.gz"
    sha256 "497d0463ff3316681da6c0b9e8d06cb465d61abce00b613ab42226175644d1bb"
  end

  resource "py-key-value-aio" do
    url "https://files.pythonhosted.org/packages/42/dd/c3dc36b227fccce1ba6e049784fc4b77b7119702fc7cf50afe84f5f35be4/py_key_value_aio-0.5.0.tar.gz"
    sha256 "20808520093cf8ae005a0ecb89a0cf1875859b48f1087f4ba262b3adc1f80c5b"
  end

  resource "pyasn1" do
    url "https://files.pythonhosted.org/packages/88/7e/3c0da41061a2021cac7cd524fd57092adbe5b515e8bf9005702e366802e2/pyasn1-0.6.5.tar.gz"
    sha256 "6b11616a6bcf3a40e635f082bb232fa57b5e0dd7f517bd7ddd69ec3794508a47"
  end

  resource "pyasn1-modules" do
    url "https://files.pythonhosted.org/packages/e9/e6/78ebbb10a8c8e4b61a59249394a4a594c1a7af95593dc933a349c8d00964/pyasn1_modules-0.4.2.tar.gz"
    sha256 "677091de870a80aae844b1ca6134f54652fa2c8c5a52aa396440ac3106e941e6"
  end

  resource "pydantic-ai-harness" do
    url "https://files.pythonhosted.org/packages/a0/a8/e89bf23b105b19a31d3fefbdcdd843e6cecc4dc571fb23f76809081c7a31/pydantic_ai_harness-0.79.0.tar.gz"
    sha256 "b671c2a39fe7ab902f099d3a7b30b4e3f0347725e09343ad4d2b66c27915e980"
  end

  resource "pydantic-ai-slim" do
    url "https://files.pythonhosted.org/packages/51/e8/ecafcbf3d7eaacd6ccb2fd6d71e871e332429b5035ba19db106f367166e1/pydantic_ai_slim-2.79.0.tar.gz"
    sha256 "c86c3bb17cacce9ff7d84b3bb634e3287407ebc27b383e8e883fac946cf8dd8b"
  end

  resource "pydantic-graph" do
    url "https://files.pythonhosted.org/packages/d6/9f/b580cb8e36f56a964c53fb16df306b6066ce2e1f7cecf6e5c2f2ea4c2c4d/pydantic_graph-2.79.0.tar.gz"
    sha256 "08507a5d6fdb5ceb55da58bc6cb78af18eb02ddecd7d3b3fac0935c79f87234f"
  end

  resource "pydantic-monty" do
    url "https://files.pythonhosted.org/packages/5e/19/69795f097241cecdd3a017bc8cabfa2fb97c07149fe5c698a0d7fb315638/pydantic_monty-1.7.0.tar.gz"
    sha256 "f55ba221e9e30ad010ec415fa88c97f159698e95983b1afded3b277f8b67dcb6"
  end

  resource "pydantic-monty-client" do
    url "https://files.pythonhosted.org/packages/88/a4/58dd2e5b29f07c287a02785463a46d4b0fde853455fdfda53d503657b485/pydantic_monty_client-1.7.0.tar.gz"
    sha256 "5c98a1475012d9768604b15ae18a660e1a46e8abe90aea5b96e6d58b003b05db"
  end

  resource "pydantic-monty-runtime" do
    url "https://files.pythonhosted.org/packages/2e/3d/dc8e323aed1edc7fc636a3233340cc1971bb3304e26fac032b86659b05f5/pydantic_monty_runtime-1.7.0.tar.gz"
    sha256 "d01cf0c702993ce6bfc41a12218fe1b202fb6cc8a183280823b92accd9fae9cb"
  end

  resource "pydantic-settings" do
    url "https://files.pythonhosted.org/packages/5b/4f/bc9ffaa137ad0f0b0391632531e089cb0a6cfc879d7ef3185cfc00af60ab/pydantic_settings-2.16.4.tar.gz"
    sha256 "673acf91cd87e608bdebb9fe45796ba643714357299f9484642d5601b145b508"
  end

  resource "pyfiglet" do
    url "https://files.pythonhosted.org/packages/c8/e3/0a86276ad2c383ce08d76110a8eec2fe22e7051c4b8ba3fa163a0b08c428/pyfiglet-1.0.4.tar.gz"
    sha256 "db9c9940ed1bf3048deff534ed52ff2dafbbc2cd7610b17bb5eca1df6d4278ef"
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

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  resource "referencing" do
    url "https://files.pythonhosted.org/packages/22/f5/df4e9027acead3ecc63e50fe1e36aca1523e1719559c499951bb4b53188f/referencing-0.37.0.tar.gz"
    sha256 "44aefc3142c5b842538163acb373e24cce6632bd54bdb01b21ad5863489f50d8"
  end

  resource "regex" do
    url "https://files.pythonhosted.org/packages/a3/50/bb8d8b1a075eaa627f45adea2e24d3b353fb1f0905914617daa742e68b15/regex-2026.12.2.tar.gz"
    sha256 "1d7cb427e5d86beb77bfa298a648f6079a31b261baec467b15b134b33c31fed1"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "secretstorage" do
    url "https://files.pythonhosted.org/packages/1c/03/e834bcd866f2f8a49a85eaff47340affa3bfa391ee9912a952a1faa68c7b/secretstorage-3.5.0.tar.gz"
    sha256 "f04b8e4689cbce351744d5537bf6b1329c6fc68f91fa666f60a380edddcd11be"
  end

  resource "sniffio" do
    url "https://files.pythonhosted.org/packages/a2/87/a6771e1546d97e7e041b6ae58d80074f81b7d5121207425c964ddf5cfdbd/sniffio-1.3.1.tar.gz"
    sha256 "f4324edc670a0f49750a81b895f35c3adb843cca46f0530f79fc1babb23789dc"
  end

  resource "sse-starlette" do
    url "https://files.pythonhosted.org/packages/12/c0/eb8c9eec5c0e29ce2a1c4d4654ddfb06c77b52b4db63ab40226198456be6/sse_starlette-3.7.1.tar.gz"
    sha256 "9a8256e3e80a0fdc8d1dec14f2bb0b3f304c99f23a6d4d26c61ff50145761597"
  end

  resource "starlette" do
    url "https://files.pythonhosted.org/packages/48/bb/3d8757f21e9a53d9035c9eb039a777047139a16bfdbedfc7a58241c3d914/starlette-1.10.0.tar.gz"
    sha256 "b8399098d4c1e3522734f7235dc79b1fc967f96cf139c81e0fa30479e0685f9b"
  end

  resource "tenacity" do
    url "https://files.pythonhosted.org/packages/47/c6/ee486fd809e357697ee8a44d3d69222b344920433d3b6666ccd9b374630c/tenacity-9.1.4.tar.gz"
    sha256 "adb31d4c263f2bd041081ab33b498309a57c77f9acf2db65aadf0898179cf93a"
  end

  resource "termflow-md" do
    url "https://files.pythonhosted.org/packages/22/ec/cf38d819349ab852baded77dff992012a3cd4614461191676eeb32549f3d/termflow_md-1.0.0.tar.gz"
    sha256 "0e146d3165e8a9a23c708110759327ef05f093b904cdfe727b687f4c65dcb3c0"
  end

  resource "tiktoken" do
    url "https://files.pythonhosted.org/packages/66/62/167a842aa0429d45f5e797354fd4343a96f6043d67d0513c675c7b8d36e6/tiktoken-0.14.0.tar.gz"
    sha256 "231dec90efcdccf1b565a1416107736f1e09b1a08fe736ef9d6363e626d03874"
  end

  resource "truststore" do
    url "https://files.pythonhosted.org/packages/ee/9f/c5201d42a484c061e528825fc8e2d565f5abd50a4ced6fb7d29c4ec99b2b/truststore-0.10.5.tar.gz"
    sha256 "30d36967ccaded5cbb38d602c433f53600036c79d502f4533a49b60a03bbefcd"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/e3/05/b17359e1cefb4f909b5e40b1b90a496d987258916dbbf88e842c729f510e/urllib3-2.8.0.tar.gz"
    sha256 "63bf2ead4c879426ebf22ef2a781eeb4aa3b4ae798a0435506f8687fd5bb9b63"
  end

  resource "uvicorn" do
    url "https://files.pythonhosted.org/packages/60/32/ed1b49f4eca183639f1048bc48494c8e24386c865dce1357cd108d5871ea/uvicorn-0.55.0.tar.gz"
    sha256 "b65ae5f0f30cdcbc26a104b93d7d19723aa5f46fec3915a6c247d5795449331c"
  end

  resource "wcwidth" do
    url "https://files.pythonhosted.org/packages/26/a7/47de4acf6d05145685a9c8ac9de666af935a1cf491197e8add76d4c4f21d/wcwidth-0.9.6.tar.gz"
    sha256 "17ed780897b9dcc95eb71324425b2bc0500a6f4d4f2461db6ac4fd212daa3f3c"
  end

  resource "websockets" do
    url "https://files.pythonhosted.org/packages/75/79/590c5f0cc7d1661195aeefccb0e342b79f4c77d368d526d028821a390332/websockets-17.4.tar.gz"
    sha256 "09d3939b70df0c8ad2da145ebd50978bccaee1d565e838b0e7921a34d38571eb"
  end

  resource "wrapt" do
    url "https://files.pythonhosted.org/packages/9c/b0/f752d19e1e83ab8bd64aeccfde32ff086aee3ef08520f7340b69a8d0a4d2/wrapt-2.5.2.tar.gz"
    sha256 "551cb49e88b3722faad780303833bc4fa70685fb1773270fb98b40d39d9fddbf"
  end

  def install
    # Work around superenv breaking aws-lc-sys `-O0` needed to build CPU Jitter RNG in pydantic-monty-client
    ENV["AWS_LC_SYS_NO_JITTER_ENTROPY"] = "1"

    without = %w[jeepney secretstorage] unless OS.linux?
    virtualenv_install_with_resources(without:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pax --version")

    (testpath/"brew_agent.py").write <<~PYTHON
      from pydantic_ai import Agent
      from pydantic_ai.models.test import TestModel

      agent = Agent(TestModel(custom_output_text="Hello from Homebrew"))
    PYTHON
    assert_match "Hello from Homebrew", shell_output("#{bin}/pax --agent brew_agent:agent --prompt Hi")

    output = shell_output("#{bin}/pax --agent brew_agent:missing --prompt Hi 2>&1", 2)
    assert_match "module 'brew_agent' has no attribute 'missing'", output
  end
end
