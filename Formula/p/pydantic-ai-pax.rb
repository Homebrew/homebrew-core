class PydanticAiPax < Formula
  include Language::Python::Virtualenv

  desc "Capability-aware terminal client for Pydantic AI agents"
  homepage "https://pydantic.dev/docs/ai/pax/"
  url "https://files.pythonhosted.org/packages/65/95/b70c3ee039b878fb4dea056b44e1c3b22c3d240c9de404f7c6949f051035/pydantic_ai_pax-1.0.0.tar.gz"
  sha256 "6e003a10354000d74e5dfae278a0c1bc71d3b7258f637ab9dfacf2fdc47cc25c"
  license "MIT"

  bottle do
    manifest_sha256 "3626dc214cfe513c7c826d5628a0a9649488ed0aaaed99c6e2043742e436c8b6"
    sha256 cellar: :any, arm64_golden_gate: "4b7ddf4715b1380425e1a63e12f2e53dad786e4c6888cea4a60ff443693483cc"
    sha256 cellar: :any, arm64_tahoe:       "e94ba5117fe367afdb7f79d69ccbf360ab61548eec00c21ea793c73b8861dc5d"
    sha256 cellar: :any, arm64_sequoia:     "2ca3f6699f2978076c62d3efd582fd5e80117888fd6dc8742a7436e4a66ca5a5"
    sha256 cellar: :any, arm64_linux:       "447d93351e7989609e96c0e909b3559ab402f30cd320b4302d04be477032ae24"
    sha256 cellar: :any, x86_64_linux:      "86040501e09919f5a8bdbbe02f4eb0a60dc721b8ab5480dbccce367642f4afe5"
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
    url "https://files.pythonhosted.org/packages/22/6c/d99381b3fdd5762e1bde4242d4a1e104be4c5914f0f1d2acd841febc50ab/fastapi-0.168.4.tar.gz"
    sha256 "20f79c987662b83fffef28c71b4893335f5019638e05ab99d9da7c836bed107a"
  end

  resource "fastmcp-slim" do
    url "https://files.pythonhosted.org/packages/39/2b/7b369d779441ad654bb09792aeb0aabccc36bff23401413fc9cc51fb6429/fastmcp_slim-4.2.11.tar.gz"
    sha256 "0fd9cd6a10602eafe78359dc35d07d22fd11f6238d9fe837d8adf77370ddbfb2"
  end

  resource "genai-prices" do
    url "https://files.pythonhosted.org/packages/2b/f5/0eff10cc379be35940b1ff315521f82d079577b0274a0431c52e70f1f78e/genai_prices-0.4.1.tar.gz"
    sha256 "e4e439fce1134014e2737fd0d56d9db77a7c4978248fc75ce711921d40d480ba"
  end

  resource "google-auth" do
    url "https://files.pythonhosted.org/packages/26/2b/92aed12f9db3d91370db1d0b6245f13a98154a1606080fdf97c6cdca41dc/google_auth-2.63.7.tar.gz"
    sha256 "98b2b03bdd951e643512e34d3da528c1a7af85d4d2fead61512c3f5a89a3b944"
  end

  resource "google-genai" do
    url "https://files.pythonhosted.org/packages/8c/47/e6300a3eacb9fe8bae0e275f588feeee9437975e6287e6cc3443a8c1b95b/google_genai-3.12.0.tar.gz"
    sha256 "e233c0abebb06674a3f6f93ba1c98c6886f98b515e68b254a3f5a7d71962dd78"
  end

  resource "googleapis-common-protos" do
    url "https://files.pythonhosted.org/packages/62/b6/bc095b23a3e0d978e75c8c18cabe4c11f791837410670e4486f0d539bfba/googleapis_common_protos-1.76.0.tar.gz"
    sha256 "71db0e44a1d4c2dd024ebad44ca67129cc1e2892e4861df466764749d5ef8642"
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
    url "https://files.pythonhosted.org/packages/9a/20/8c1f26cf52b727ffa85be9d914f43ddc99c9480a92730590e558968ce637/jiter-0.21.0.tar.gz"
    sha256 "7c16b3907517644790b72a5c1616096caf355a018ef4431273b15493ce0b1eb8"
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
    url "https://files.pythonhosted.org/packages/f3/e6/5ce1a06d57301ef256a746bf8633547560079c33b9b5844a3350098caebc/logfire-6.3.0.tar.gz"
    sha256 "5abe7b560c67cfb70f7473b128ba31b136e69f4605bf1c57637d833204525b98"
  end

  resource "logfire-api" do
    url "https://files.pythonhosted.org/packages/aa/19/f4244b34c1d71b8d8d1af6d5b1f31cdca4cd375fc98d8e9cdd153fe54470/logfire_api-6.3.0.tar.gz"
    sha256 "5605b2f6a7271f3436e4397736aa65ebff8f260fec09a7b9e062b6c4b714cc4e"
  end

  resource "logfire-sdk" do
    url "https://files.pythonhosted.org/packages/59/1e/671f43b131f843d6535eaf823f30bc69a83e607766569ed9c048136b27b5/logfire_sdk-6.3.0.tar.gz"
    sha256 "931d65e6ee54d2098de501c275f95e1efe070ffbc128c5f1d582d280b016971d"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "mcp" do
    url "https://files.pythonhosted.org/packages/b4/15/6cf6ac2bd3132052f1339f366a5684940083a291834ce973bd6cead7c083/mcp-2.4.1.tar.gz"
    sha256 "9617ceb4193b1f6600c38749a71a5ec707fbc1201f8ae5bff2d951252eb5030d"
  end

  resource "mcp-types" do
    url "https://files.pythonhosted.org/packages/7b/c6/7826eabde68c0a74093477d0f07d81b418ceaa49812a5e19d8745c017af9/mcp_types-2.4.1.tar.gz"
    sha256 "330e190ecf6bf41386cf101fd275545f68479887c2c44d622658d749b367295a"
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
    url "https://files.pythonhosted.org/packages/64/d7/68cd40db32cd7132c555bc0260d2f210357fafb6d7484d4669cd243666b1/openai-3.76.0.tar.gz"
    sha256 "a369cbec214472870cc821f3bac0129cfeee22d2bced4bd1575618ae221c566e"
  end

  resource "opentelemetry-api" do
    url "https://files.pythonhosted.org/packages/ce/34/4c10355ecd42186c1b6585ec1bb8515e7ea2b62aa271664feb60f723e9e1/opentelemetry_api-1.46.2.tar.gz"
    sha256 "8d740299afccbd592fce4e3b37cb48f5f4719ed1ace5415b6e5db9654725ad16"
  end

  resource "opentelemetry-exporter-http-transport" do
    url "https://files.pythonhosted.org/packages/c1/db/a5a34c9d3139ed5c5990215079b91bd1642e5deae952e67fb00cde82ff67/opentelemetry_exporter_http_transport-0.67b2.tar.gz"
    sha256 "4760070e15a3ae62ecbd82f3ac0534237330afb88972935c271ddae44a762564"
  end

  resource "opentelemetry-exporter-otlp-common" do
    url "https://files.pythonhosted.org/packages/1a/53/62f7f16e0b801a77891a7d8ab10b1b8514437b8b15ea19e4daba52b6e399/opentelemetry_exporter_otlp_common-0.67b2.tar.gz"
    sha256 "a3e5404a721af0f3a4232f49c26113eaf5ead0bc3528672c92502dd0a9e799e8"
  end

  resource "opentelemetry-exporter-otlp-proto-common" do
    url "https://files.pythonhosted.org/packages/c7/f5/029e9d2a91ac78150b93993550dbcd8c297458098480e7912ba131ed4083/opentelemetry_exporter_otlp_proto_common-1.46.2.tar.gz"
    sha256 "c0ecdecc4b61d05e5c9de29f86f89eac295a0320b26caf36f39b0c032ac87fdd"
  end

  resource "opentelemetry-exporter-otlp-proto-http" do
    url "https://files.pythonhosted.org/packages/b4/c3/4368ba3a0da31085a49d818cab9576049b6d1977f99f6268018a44addb4a/opentelemetry_exporter_otlp_proto_http-1.46.2.tar.gz"
    sha256 "3fcceba18abd20c227250ec025c7f611f1db401a1f30707e6cabc903af8c9b6d"
  end

  resource "opentelemetry-instrumentation" do
    url "https://files.pythonhosted.org/packages/4d/fe/e2c28e4d8a0b6240390aecd3713215136159caf5e2a7235d826da24fdbcc/opentelemetry_instrumentation-0.67b2.tar.gz"
    sha256 "8fc455d16876dedab0289262dcc98af304641fcffcbd76065f8aafa396fe9cd8"
  end

  resource "opentelemetry-instrumentation-httpx" do
    url "https://files.pythonhosted.org/packages/e3/cd/4dbd97fcc80b6e462851ab92f395f7611a572fd68375ea38d36d5a81caff/opentelemetry_instrumentation_httpx-0.67b2.tar.gz"
    sha256 "d9798952a10b3a48304ff69b3cb772cc997a896179922c637343489c89f84396"
  end

  resource "opentelemetry-proto" do
    url "https://files.pythonhosted.org/packages/ac/b1/35cee3bff8946309e55c4833ca71783e8fb0bfe51806434befa72e486a41/opentelemetry_proto-1.46.2.tar.gz"
    sha256 "2e9a64b5c4ede462fd40fb652df83056ed2dd5b1f0635bc9558bb7363a39a3e9"
  end

  resource "opentelemetry-sdk" do
    url "https://files.pythonhosted.org/packages/9a/cc/44fc87fca6fb42087e4897e5cffa5064277b838b55e66a7cf1c6c9ccef0b/opentelemetry_sdk-1.46.2.tar.gz"
    sha256 "b7d4f1089b9ffcd76a786c3531a9b781bfa546204828fb154d6b5900bf62c8da"
  end

  resource "opentelemetry-semantic-conventions" do
    url "https://files.pythonhosted.org/packages/c7/23/48b8eaade2d11e6e72631fa1c6fec657fb9599a31336e6e6b7585d08a7b7/opentelemetry_semantic_conventions-0.67b2.tar.gz"
    sha256 "cdde2abfd9599c97a4bcf297a1554806e5b006f86e5213897ec6c14505bc4f90"
  end

  resource "opentelemetry-util-http" do
    url "https://files.pythonhosted.org/packages/34/1c/627fba82929458ec817ac0ff971da77d34b77105c35fd574c7f56f2452b9/opentelemetry_util_http-0.67b2.tar.gz"
    sha256 "eed670c937cdc3627435a3f7890cbeb8b2038ae2a6d5af63f070c3b741da09ca"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
  end

  resource "prompt-toolkit" do
    url "https://files.pythonhosted.org/packages/7d/ea/39b988c938f75cb75d7045b5c69f8bfed47ee2152c8837fb403de29d6fb8/prompt_toolkit-3.0.53.tar.gz"
    sha256 "9ec8a0ad96d5c56148b3f914aa79c1564c3fde5d2e6b876e7bc327e353cf8fa6"
  end

  resource "protobuf" do
    url "https://files.pythonhosted.org/packages/09/7c/fce343fae4aba7b09f027d29c98eb005dc464f7ba12eb3b6b43187c3a178/protobuf-7.37.1.tar.gz"
    sha256 "31850dc4fd9169be656bcf8f02821cf58f952e50470e5d528490e07d0cdf6019"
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
    url "https://files.pythonhosted.org/packages/91/f0/bad8abfd4d9599c6c18604f82a230c73be12a1e69025d8abcd68a5b605e5/pydantic_ai_harness-1.0.0.tar.gz"
    sha256 "8e3b25830d853d69981f1672802c4faea499275b7b9f7b04bdb18d7a9e4ddd33"
  end

  resource "pydantic-ai-slim" do
    url "https://files.pythonhosted.org/packages/0f/dc/609ab0c41a2c33dd4698484410897d9412d82c063afb4a56b7c0f335da32/pydantic_ai_slim-2.84.0.tar.gz"
    sha256 "4207244c0dd502b7119f932ce43035ce1b2dffbdf613f1332385fe74410ae8a7"
  end

  resource "pydantic-graph" do
    url "https://files.pythonhosted.org/packages/75/0b/d41edea6fe2c00c2e3820384aba5b2c06fa8bf06ab3629650d5bfafaff4a/pydantic_graph-2.84.0.tar.gz"
    sha256 "e4d833c4206e65aa948062d3ea739d22dd7002394133582c2fb24e1f928d02ca"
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
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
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
    url "https://files.pythonhosted.org/packages/d9/ba/c90ca0c8ab62bd547a9d200c2402c19147c2247f5deb4e21701474398be0/regex-2026.12.19.tar.gz"
    sha256 "a37cc60c211acc3964e62acea22188636f90c6d4a017e0b1adf171219f7ae724"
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
    url "https://files.pythonhosted.org/packages/91/87/250059077b15ef8892c054aa12a5cf4c7dc9e546c5d91bc07ccfb04c6e56/starlette-1.11.2.tar.gz"
    sha256 "1b1fea89bb142be4c71d5f5570ad4f113a418c5909c5bb351a69a041a4cd89dc"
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
