class PydanticAiPax < Formula
  include Language::Python::Virtualenv

  desc "Capability-aware terminal client for Pydantic AI agents"
  homepage "https://pydantic.dev/docs/ai/pax/"
  url "https://files.pythonhosted.org/packages/22/5d/b91eba08d519bf3b15b077853d5bb2d35660059da59df554fd4505f04eac/pydantic_ai_pax-0.82.0.tar.gz"
  sha256 "83db5365b332eca3e2be7f764954bfb6a4c327338bacb6e0ef924fdf55518ac6"
  license "MIT"

  bottle do
    manifest_sha256 "7a78f24fa9fd8511b349331903e2ea33a56229ca702658c1af328a1c0c1dc2a7"
    sha256 cellar: :any, arm64_golden_gate: "992fa2e658c6d7fcceff1f14ff1a31cc692f879b320899af0371fedc203a1b2a"
    sha256 cellar: :any, arm64_tahoe:       "cc13d3da8e95e42f247a39be53f5a87937f6fdbd84444781875fbc1f3dc26196"
    sha256 cellar: :any, arm64_sequoia:     "8e393663d40bf96e02f786f25db7e7ce58bce3848473005ca580bd9f9f501f8e"
    sha256 cellar: :any, arm64_linux:       "2065ab77c39ea1b258bea55c044a339744833bb8d86c854af50245f3e2a4915d"
    sha256 cellar: :any, x86_64_linux:      "ecd9d92906e918e54a0ecf8b45422c98b1efac8d1bbdf26b0ec791505a459f62"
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
    url "https://files.pythonhosted.org/packages/e5/b9/570246f21802acfa816a10c8e349ef54902b6f32156ab9bb8c8c214e51d3/agent_client_protocol-1.2.0rc1.tar.gz"
    sha256 "1e72d90197cb355c1d62e2d3ed084047e5986b7ec5d9d20435bf33fa730d3bf1"
  end

  resource "aiofile" do
    url "https://files.pythonhosted.org/packages/3c/44/197525c542b37df85ee833888a78870e1d6edc35ad71b4de6c133e322880/aiofile-3.14.0.tar.gz"
    sha256 "f1ffb649886ebeae06dc7f756d47006310fd1dfa212f42a740e58f01f0ab04e8"
  end

  resource "annotated-doc" do
    url "https://files.pythonhosted.org/packages/0b/7d/bdbf3062e5dae31da8b3de1e3269110beb93d268df4a7f6d22b167c6cee0/annotated_doc-0.0.7.tar.gz"
    sha256 "0a30ef8f5322a4173720ae6712dc9a5e58f5a19868f3f167b4b5778db066c2b5"
  end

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

  resource "authlib" do
    url "https://files.pythonhosted.org/packages/80/71/c9c93ab116069720d99643768e7099ad47b2792c95abf0be47be1f228e93/authlib-1.9.12.tar.gz"
    sha256 "b963a6dec9d0412ec1566432083d2772c7b06e6fc617192043381a031386b44e"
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
    url "https://files.pythonhosted.org/packages/14/7e/21d62ed8a9fc28de1eeb6fac2049363ba00094c203f61469d5b58463b41c/caio-1.0.0.tar.gz"
    sha256 "73c0f37b67fd058ecbe46b981177eda48f76c28b98501aae6fb3390b2bc3f815"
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
    url "https://files.pythonhosted.org/packages/de/dd/09a609d780b34e6d4350036f00422574139c3f242bba8436affae96d3f87/fastapi-0.168.1.tar.gz"
    sha256 "d1fb01eb0cd91bb28f9363dd7b5f836e51d38df9d03361fe936d968354cb3d28"
  end

  resource "fastmcp-slim" do
    url "https://files.pythonhosted.org/packages/66/ae/bedf2135793da694fabce6732d2ae7ca39182c70f6b07ca293260a7d132e/fastmcp_slim-4.2.5.tar.gz"
    sha256 "bcb07c8f81c223c102da1e6c74dcc547fa1e753b90d5441ead8161cd2d25bd97"
  end

  resource "genai-prices" do
    url "https://files.pythonhosted.org/packages/b6/77/b3350463b7127569c6462fdcbcac384d17ffa3663c1be64a71cf43065ef5/genai_prices-0.4.0.tar.gz"
    sha256 "acf76956122ddb79c9e6a0fc4991955f79fe083b9cc4ba0f083b2af264744024"
  end

  resource "google-auth" do
    url "https://files.pythonhosted.org/packages/26/2b/92aed12f9db3d91370db1d0b6245f13a98154a1606080fdf97c6cdca41dc/google_auth-2.63.7.tar.gz"
    sha256 "98b2b03bdd951e643512e34d3da528c1a7af85d4d2fead61512c3f5a89a3b944"
  end

  resource "google-genai" do
    url "https://files.pythonhosted.org/packages/0b/8c/c66b2735e6a7c4239a5adddd37382381e6b63feb4592d044c6e7b192296c/google_genai-3.11.1.tar.gz"
    sha256 "b6f9e516e0ac2bc180dc9c9f20b34e270c0ebb7e9cde5fadb7f19ebb9f6efaa4"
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
    url "https://files.pythonhosted.org/packages/5b/0a/1876043c01e3b70e99f7191e7ee27d7814ce78c53bbd45192fe49b4b1f1d/httpcore2-2.18.1.tar.gz"
    sha256 "102fedc5041ea203b7776445c5a3a41566d8225b030a4bb33cd9c7486645cd5e"
  end

  resource "httpx" do
    url "https://files.pythonhosted.org/packages/9a/d5/b4d2c4d397b7c0222635cd069098f232fb5cba31f6749e77b339e263b52c/httpx-0.29.0.tar.gz"
    sha256 "700928ee6c1f4213795e67c47eba8f8553639069fea89199f71d654e38edc593"
  end

  resource "httpx2" do
    url "https://files.pythonhosted.org/packages/07/34/15ac43ec1628a2528169ae86189ebdfa59bf7987e75fe3060a858f3c0902/httpx2-2.18.1.tar.gz"
    sha256 "f88c9d269efd0b6ee4a8e646a58d2729e91deca8573c99b735de5c9623cb58d6"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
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
    url "https://files.pythonhosted.org/packages/14/74/186d547d973ce15dab68d6cc895ce581242ad398b1565db56e5d317d593f/jiter-0.20.1.tar.gz"
    sha256 "948631fbd1bd964a076dc39d6356bc6effb2b274c9f8b9ea214bb9040d6d2513"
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
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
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
    url "https://files.pythonhosted.org/packages/fc/8c/43aed2d4019381d47a60e2a1ffac93ba8874a7f4be55ea085e89cb48ff32/openai-3.72.0.tar.gz"
    sha256 "f61827ddd51b8bbbe9f889633630f26a0faad93cd3e1aeac6db43578b53d68dd"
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
    url "https://files.pythonhosted.org/packages/a2/2d/ee27732f2e2f29a14cbeaebfb5ffd4cd35e1d4336116dfc868c66b8868e6/platformdirs-4.15.1.tar.gz"
    sha256 "37a065fca59e22cfaa8774a1782e1583323c7675f6c2561f69a015d6669f6251"
  end

  resource "prompt-toolkit" do
    url "https://files.pythonhosted.org/packages/7d/ea/39b988c938f75cb75d7045b5c69f8bfed47ee2152c8837fb403de29d6fb8/prompt_toolkit-3.0.53.tar.gz"
    sha256 "9ec8a0ad96d5c56148b3f914aa79c1564c3fde5d2e6b876e7bc327e353cf8fa6"
  end

  resource "protobuf" do
    url "https://files.pythonhosted.org/packages/27/0a/5c3fb7b817c1ff3be1813a36ffc22cfdd92777109d6e630b7eead6a26eb8/protobuf-7.37.0.tar.gz"
    sha256 "0d80590cc4d9a7b0ef96537fe9e4dcb5abc9219eea11c8f1db59156940a8ea68"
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
    url "https://files.pythonhosted.org/packages/c3/7c/86551bb5601aa29ed7cabe2fd4f955967cb30d952b80c956c6b6f64fc0af/pydantic_ai_harness-0.82.0.tar.gz"
    sha256 "e13acbb58d58815fcc78e3745f8864f703780e20a6428ef02026451ab4577944"
  end

  resource "pydantic-ai-slim" do
    url "https://files.pythonhosted.org/packages/c7/7e/dd7b065fd90fd1bf3c2a5a3be1657dfdddadc7dc7822f7ca6eeddff49d09/pydantic_ai_slim-2.82.0.tar.gz"
    sha256 "be9bc7c12e41fdd7c80e3f2fe97de7a6c808c6d9e8bb4550635f933d1e80a878"
  end

  resource "pydantic-graph" do
    url "https://files.pythonhosted.org/packages/2b/47/8d7d966bf91a081040929e628d4d81738eba392c3ee036ec668d5829ba2f/pydantic_graph-2.82.0.tar.gz"
    sha256 "6da1233719e07bb2c37f522a3602cc5524d6c7f88d9b4e451b769ece475a8204"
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
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "referencing" do
    url "https://files.pythonhosted.org/packages/22/f5/df4e9027acead3ecc63e50fe1e36aca1523e1719559c499951bb4b53188f/referencing-0.37.0.tar.gz"
    sha256 "44aefc3142c5b842538163acb373e24cce6632bd54bdb01b21ad5863489f50d8"
  end

  resource "regex" do
    url "https://files.pythonhosted.org/packages/d0/26/2cd27250d7c1734919a02a3a4db7212e4ea3615ccf24109d9f5bc4258692/regex-2026.12.10.tar.gz"
    sha256 "85c33bab61df950b78b0084d72bd1ef636da68aaab453bd7a9852d3cbdb98c0f"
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
    url "https://files.pythonhosted.org/packages/e5/74/65d52700401033bd2a0f230f92d909c66e08057a8adbe910acf5ad77bce0/sse_starlette-4.0.1.tar.gz"
    sha256 "9c17694696fc98f91a5bf2b358c9e2d6c9269e44ad452f4f8feb5c124dcc9e38"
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
    url "https://files.pythonhosted.org/packages/85/59/93e7cf2ecc0ed0c36fa6c7e6b1dfd50d86c58a44791e9612766bd6b16b5c/termflow_md-1.1.0.tar.gz"
    sha256 "c18b3fb4a678853f96c3e98e129692ef46639ba5146b34f9d1d3430c03fcfdf9"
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
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  resource "uvicorn" do
    url "https://files.pythonhosted.org/packages/2c/8f/89bff6f7703a2663a234374ee3ae9ec6b99815cb4cfbec2b9f78f781b749/uvicorn-0.58.0.tar.gz"
    sha256 "fa388b2da85283ab6fe2d656cff2c5e067c510b10db907ef71b5903deca4c62f"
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

  allow_network_access! :build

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
