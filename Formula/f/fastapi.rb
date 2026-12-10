class Fastapi < Formula
  include Language::Python::Virtualenv

  desc "CLI for FastAPI framework"
  homepage "https://fastapi.tiangolo.com/"
  url "https://files.pythonhosted.org/packages/f5/63/f2aeefc037d4057c2c8d81fe7f1062c62e62a33b3e04339a2b5f5e036e65/fastapi-0.166.0.tar.gz"
  sha256 "187beb3fa5a749e0644fe90fd4b4cd9f0569e67dc04901b04da9a941a19c2db7"
  license "MIT"

  bottle do
    manifest_sha256 "310c2c759c084820ba30415196c6895166751667aa99c2a7ae76a8a809e2a11d"
    sha256 cellar: :any, arm64_golden_gate: "c31633d0ff3fbe702508a9281f0ef0ab631c4005437222ec50ba4681e819762c"
    sha256 cellar: :any, arm64_tahoe:       "ba35cfc2eb90ef52ce601f9407a3018f5f68838f47d56960c3fecbfd6e30e8b1"
    sha256 cellar: :any, arm64_sequoia:     "2da32c4702556a65108a3a2dad1f3bfe9a282e415d490c1fc6b49693a07782df"
    sha256 cellar: :any, arm64_linux:       "815d71a976c79039425c4258d9aa45c447af1633730f2af86223393855b8db10"
    sha256 cellar: :any, x86_64_linux:      "0338bfe0b5cadaab52432f457fb259fca2799d185fee26d12220f6524209b4db"
  end

  depends_on "rust" => :build # for annotated-doc
  depends_on "certifi" => :no_linkage
  depends_on "libyaml"
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"

  pypi_packages package_name:     "fastapi[standard]",
                exclude_packages: ["certifi", "pydantic"]

  resource "agent-detector" do
    url "https://files.pythonhosted.org/packages/b3/92/2c3e2ad5ce9683876729034082af19cfb3fbafd1c298b22a0b0c10ecfdc5/agent_detector-2.0.0.tar.gz"
    sha256 "19c8ae185dbdca23c24abdcd8ac2cf58b8e84dc284c6f6db536656601f9ffc3f"
  end

  resource "annotated-doc" do
    url "https://files.pythonhosted.org/packages/0b/7d/bdbf3062e5dae31da8b3de1e3269110beb93d268df4a7f6d22b167c6cee0/annotated_doc-0.0.7.tar.gz"
    sha256 "0a30ef8f5322a4173720ae6712dc9a5e58f5a19868f3f167b4b5778db066c2b5"
  end

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "detect-installer" do
    url "https://files.pythonhosted.org/packages/cd/eb/77b0cc7fc0235b0495b32410edebe14cf6757b826135a7f92bb0f5d843b9/detect_installer-0.2.1.tar.gz"
    sha256 "85f889d4d19c1caf5bef89ef389eb920cd8c6c2a868e1eeceec24527b93021e7"
  end

  resource "dnspython" do
    url "https://files.pythonhosted.org/packages/76/49/900383b471c645a3c397f47b3211d1fcecb3a540c98f683494cdf86b33de/dnspython-2.9.2.tar.gz"
    sha256 "8d4d39a513e649d634004ce4d39ade2352efcea472a0247535a5c2d18a9d7ba9"
  end

  resource "email-validator" do
    url "https://files.pythonhosted.org/packages/c0/4d/f5e9d9de19f4b8f9e33d802fe3efb0ef96e88d4d6d45d604f335bef2f1ef/email_validator-2.4.0.tar.gz"
    sha256 "be487bc50bc3bd832a98515a55a15649d9bec06d954fa178663190714b6c4ee1"
  end

  resource "fastapi-cli" do
    url "https://files.pythonhosted.org/packages/d8/5e/3a9e46c4cd730cfe564a86553772b00e5bcebf773da470941ea862ca0b2b/fastapi_cli-0.0.34.tar.gz"
    sha256 "7eeb74cf83edd75d22a9289713db03d8a0be3ed7a8daa48a3703a12d4f2a4615"
  end

  resource "fastapi-cloud-cli" do
    url "https://files.pythonhosted.org/packages/66/a3/14ff1443c97be8fd49aa9888d04498a28f8d4e028620a6f8dcae75fe6aac/fastapi_cloud_cli-0.29.1.tar.gz"
    sha256 "f005544c02aa25661d937ed449e6125a17ebf2c3c4aa51dfa5e6e9d38a1f671c"
  end

  resource "fastar" do
    url "https://files.pythonhosted.org/packages/cc/52/5bee9a672f418008d34c708d66e89e8f6fed8f0812f406a1c92fb5e393a8/fastar-0.12.0.tar.gz"
    sha256 "bba71522eae6a7627a5514ffdd4ac9645ef27d82e23931d79fd974bb49c3f2ad"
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

  resource "httpcore2" do
    url "https://files.pythonhosted.org/packages/5b/0a/1876043c01e3b70e99f7191e7ee27d7814ce78c53bbd45192fe49b4b1f1d/httpcore2-2.18.1.tar.gz"
    sha256 "102fedc5041ea203b7776445c5a3a41566d8225b030a4bb33cd9c7486645cd5e"
  end

  resource "httptools" do
    url "https://files.pythonhosted.org/packages/3a/ec/deed52912ab7ca6c0b12859330c571c60c61d7267b341b28951fcbf13694/httptools-0.9.0.tar.gz"
    sha256 "d484ebb7e3a3f3597b0f645fbd1b85633674ca808c1f5ba11c2caf7c66f5c8b6"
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
    url "https://files.pythonhosted.org/packages/7b/f2/49de8a3ad60ecb57466235a74f9446cf644604ae187b9d8bde736ba95a62/idna-3.21.tar.gz"
    sha256 "13c8b14853c5c336eaab526f3390817e9c8fcd8fa175abdd1a7480a5c94f99cb"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/16/fc/cee2c45553c9a9bf77d8b0c391560c556d7ed756b1f0bb35eb5d48db09ea/markdown_it_py-4.3.0.tar.gz"
    sha256 "91a58fa5b72c71a40cf7177250fd767480d7a2bb3ac426ccfb76fb90305fdaaa"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "opentelemetry-api" do
    url "https://files.pythonhosted.org/packages/7d/b0/99de1d44362c8cafb4ea383f28274fd5af2c06ca538983c912e1f9a6ec67/opentelemetry_api-1.46.1.tar.gz"
    sha256 "070965952c8c5c5fe4784b19c1a413aaa9d4f9e0651bc3cbac4aa8a74888acd9"
  end

  resource "opentelemetry-exporter-http-transport" do
    url "https://files.pythonhosted.org/packages/6d/5c/e30fb963046b21ae262c50f7260798ed96c4b038d82911c3615f127a4840/opentelemetry_exporter_http_transport-0.67b1.tar.gz"
    sha256 "2e55ea4688b72b235959863f049d086028cf07adbcae7b7f92921bba19080645"
  end

  resource "opentelemetry-exporter-otlp-common" do
    url "https://files.pythonhosted.org/packages/cb/e6/ce2dccabd4ae43a1ad70b8b16d7fb2545caad25eb139e145d31505d435a0/opentelemetry_exporter_otlp_common-0.67b1.tar.gz"
    sha256 "86e3687eccce3a4c6adc4c499050c51c8f88c8b8bb4708373500ed7a8df947fb"
  end

  resource "opentelemetry-exporter-otlp-proto-common" do
    url "https://files.pythonhosted.org/packages/4b/cd/45da1ba26eb0e895d13c3289d6c1d629b785327d508207fa4032bdae65c7/opentelemetry_exporter_otlp_proto_common-1.46.1.tar.gz"
    sha256 "5f41c35139e0979c1eb5268cebdb4beed84fbd53f957c966a886f77b28669d95"
  end

  resource "opentelemetry-exporter-otlp-proto-http" do
    url "https://files.pythonhosted.org/packages/01/f0/bbd2763496c87d2be2929d6c638a956798be1bcb42dfc896a892069e0540/opentelemetry_exporter_otlp_proto_http-1.46.1.tar.gz"
    sha256 "3f568c0942f0ed12f9b51a416722d0d562830b4a387102ed64fb2b216023f957"
  end

  resource "opentelemetry-proto" do
    url "https://files.pythonhosted.org/packages/a4/5b/d928384858444ab124ad6da394a2f430832cd28071bbb917835095afae24/opentelemetry_proto-1.46.1.tar.gz"
    sha256 "a7548cab4c5211b75ca87f8cc8a49dff19d2f70785fd7074833604401e5b4234"
  end

  resource "opentelemetry-sdk" do
    url "https://files.pythonhosted.org/packages/e0/0a/0c5c8d473771f76c4a4926f27438a68a020a08197fea1170ffde9a418dde/opentelemetry_sdk-1.46.1.tar.gz"
    sha256 "11de3f580ca275c8b7e57429c74edb5cea129f5d23222055380be67a683940ce"
  end

  resource "opentelemetry-semantic-conventions" do
    url "https://files.pythonhosted.org/packages/5d/e3/0ca58e5de2e369d4291772ec05cb7e1693dc1348e0639a4244c0d0409b15/opentelemetry_semantic_conventions-0.67b1.tar.gz"
    sha256 "5df8882bf844fb44d1a8e9be1ac71264fbb8a810e3a88bc677677f486c8e6208"
  end

  resource "protobuf" do
    url "https://files.pythonhosted.org/packages/d9/89/5b8517baa72f84a67b8a307ba953c91057af618bf40bf676f3c03551f8f0/protobuf-7.36.2.tar.gz"
    sha256 "497d0463ff3316681da6c0b9e8d06cb465d61abce00b613ab42226175644d1bb"
  end

  resource "pydantic-extra-types" do
    url "https://files.pythonhosted.org/packages/66/71/dba38ee2651f84f7842206adbd2233d8bbdb59fb85e9fa14232486a8c471/pydantic_extra_types-2.11.1.tar.gz"
    sha256 "46792d2307383859e923d8fcefa82108b1a141f8a9c0198982b3832ab5ef1049"
  end

  resource "pydantic-settings" do
    url "https://files.pythonhosted.org/packages/5b/4f/bc9ffaa137ad0f0b0391632531e089cb0a6cfc879d7ef3185cfc00af60ab/pydantic_settings-2.16.4.tar.gz"
    sha256 "673acf91cd87e608bdebb9fe45796ba643714357299f9484642d5601b145b508"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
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

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "rich-toolkit" do
    url "https://files.pythonhosted.org/packages/61/fe/e851890b72568a075a3574f760eed9014736b449fe104b16fd05a416c321/rich_toolkit-0.20.6.tar.gz"
    sha256 "04768f19438df877c6279e6e668ab0d88b5fff5c7ef3ac302838d97f7b03472e"
  end

  resource "rignore" do
    url "https://files.pythonhosted.org/packages/ff/7e/aa0640d74f6b4bb68466f5899bd5ed1680480732344c31a408504e215801/rignore-0.8.1.tar.gz"
    sha256 "2b6cf58501e9ff1b6a71c3fd66c8a105311e1f23237626fd4c9c00606bb3d30f"
  end

  resource "sentry-sdk" do
    url "https://files.pythonhosted.org/packages/63/94/c83bcad2118a98b6d4c2dd095323a5cc464f773531bbdc8daf4e8fbb3439/sentry_sdk-3.0.2.tar.gz"
    sha256 "373f0a15aec8faccfac73bc5e2936224b3ed0802d4316065d418ff3898b9a2da"
  end

  resource "shellingham" do
    url "https://files.pythonhosted.org/packages/58/15/8b3609fd3830ef7b27b655beb4b4e9c62313a4e8da8c676e142cc210d58e/shellingham-1.5.4.tar.gz"
    sha256 "8dbca0739d487e5bd35ab3ca4b36e11c4078f3a234bfce294b0a0291363404de"
  end

  resource "starlette" do
    url "https://files.pythonhosted.org/packages/48/bb/3d8757f21e9a53d9035c9eb039a777047139a16bfdbedfc7a58241c3d914/starlette-1.10.0.tar.gz"
    sha256 "b8399098d4c1e3522734f7235dc79b1fc967f96cf139c81e0fa30479e0685f9b"
  end

  resource "truststore" do
    url "https://files.pythonhosted.org/packages/ee/9f/c5201d42a484c061e528825fc8e2d565f5abd50a4ced6fb7d29c4ec99b2b/truststore-0.10.5.tar.gz"
    sha256 "30d36967ccaded5cbb38d602c433f53600036c79d502f4533a49b60a03bbefcd"
  end

  resource "typer" do
    url "https://files.pythonhosted.org/packages/f4/8f/4583099c74623e04610d9df01ff58a9217935e88fdbd4b14167ebe99c134/typer-0.29.3.tar.gz"
    sha256 "8189a53bb9684dc551e0b61e71904b323214884f2eb14bfe71aa859ae980d10a"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/e3/05/b17359e1cefb4f909b5e40b1b90a496d987258916dbbf88e842c729f510e/urllib3-2.8.0.tar.gz"
    sha256 "63bf2ead4c879426ebf22ef2a781eeb4aa3b4ae798a0435506f8687fd5bb9b63"
  end

  resource "uvicorn" do
    url "https://files.pythonhosted.org/packages/b5/ed/e5edf642fd8ce51f4695d71ce6ac8a3396bf04ddc0c58fa1e88979096117/uvicorn-0.56.0.tar.gz"
    sha256 "060a22a20146effda0dc29a84b500504a5645f357b796f2e53c075b39c3ca440"
  end

  resource "uvloop" do
    url "https://files.pythonhosted.org/packages/4f/07/10cae3b876535a0b9d7fedbafb15a25b3c076aad6908cf06810c9447c453/uvloop-0.24.0.tar.gz"
    sha256 "5249873ab53a31c2593c5edcfe0cbb334c733b3f15740e0b8576bb3b66c7ce3b"
  end

  resource "watchfiles" do
    url "https://files.pythonhosted.org/packages/b3/68/e6aa0b77d217b31f8f486ec0cdfe5e00e6e38dc0be657e7d85819b9faf0a/watchfiles-1.3.0.tar.gz"
    sha256 "99aee4a07847c06820765fd7b1b49ceac4f3f711ccb7d104655a33231de1c207"
  end

  resource "websockets" do
    url "https://files.pythonhosted.org/packages/75/79/590c5f0cc7d1661195aeefccb0e342b79f4c77d368d526d028821a390332/websockets-17.4.tar.gz"
    sha256 "09d3939b70df0c8ad2da145ebd50978bccaee1d565e838b0e7921a34d38571eb"
  end

  allow_network_access! [:build, :test]

  def install
    virtualenv_install_with_resources
    bin.install_symlink libexec/"bin/fastapi"

    generate_completions_from_executable(bin/"fastapi", shell_parameter_format: :typer)
  end

  test do
    port = free_port

    (testpath/"main.py").write <<~PYTHON
      from fastapi import FastAPI

      app = FastAPI()

      @app.get("/")
      async def read_root():
          return {"Hello": "World"}
    PYTHON

    with_test_process(bin/"fastapi", "dev", "--port", port.to_s, "main.py") do
      output = shell_output("curl --silent --retry 5 --retry-connrefused http://127.0.0.1:#{port}")
      assert_equal '{"Hello":"World"}', output
    end
  end
end
