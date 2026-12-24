class AwsSamCli < Formula
  include Language::Python::Virtualenv

  desc "CLI tool to build, test, debug, and deploy Serverless applications using AWS SAM"
  homepage "https://aws.amazon.com/serverless/sam/"
  url "https://files.pythonhosted.org/packages/f3/e9/3b18dca12f093bde4f08426f36c61732d07b1d68d785c74786916835764d/aws_sam_cli-1.176.0.tar.gz"
  sha256 "f9e40577191dd7a9a402f1da11e4d712301cfc1ee9613132805c1fc26335328d"
  license "Apache-2.0"
  head "https://github.com/aws/aws-sam-cli.git", branch: "develop"

  bottle do
    manifest_sha256 "436dba9743ea9b9ee8189d8ae7fe249ddce4ce0023014730aab443b2b370d1c2"
    sha256 cellar: :any, arm64_golden_gate: "260a94e5835be3dcf0e4331abe030d6df4641390e5cf9fed27fcf0ff55d85700"
    sha256 cellar: :any, arm64_tahoe:       "3888988b0d987db08e92e2e4b9aadf906673d6db0e07aebc097f100bd25217f2"
    sha256 cellar: :any, arm64_sequoia:     "3e6b04b33b79c5cc415232b8cfdfb74570083d243dfa29ad258b3c1c67cd1c10"
    sha256 cellar: :any, arm64_linux:       "38d76deffd971ec1733e8eac3d0bee66b957900d9eccff14765ac270a618e613"
    sha256 cellar: :any, x86_64_linux:      "244b8d84990e0e68384386974f798cd38a9ab9afdb30c5547a4077d2cc51400b"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "aws-c-auth"
  depends_on "aws-c-cal"
  depends_on "aws-c-common"
  depends_on "aws-c-event-stream"
  depends_on "aws-c-http"
  depends_on "aws-c-io"
  depends_on "aws-c-mqtt"
  depends_on "aws-c-s3"
  depends_on "aws-checksums"
  depends_on "certifi" => :no_linkage
  depends_on "cryptography" => :no_linkage
  depends_on "libyaml"
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"
  depends_on "rpds-py" => :no_linkage

  pypi_packages exclude_packages: %w[certifi cryptography pydantic rpds-py]

  resource "arrow" do
    url "https://files.pythonhosted.org/packages/b9/33/032cdc44182491aa708d06a68b62434140d8c50820a087fac7af37703357/arrow-1.4.0.tar.gz"
    sha256 "ed0cc050e98001b8779e84d461b0098c4ac597e88704a655582b21d116e526d7"
  end

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "aws-lambda-builders" do
    url "https://files.pythonhosted.org/packages/39/a9/15f1e85450981a3ee500af5c42d26bcfeaa7238eeb56db82d76814a3e8ad/aws_lambda_builders-1.73.0.tar.gz"
    sha256 "220733d4f09b8cae140d690eb6d8df47d2f394afebb0c87786a8576922829edd"
  end

  resource "aws-sam-translator" do
    url "https://files.pythonhosted.org/packages/2d/2b/b47c5c8e7f5f7df694348cc679e03904beb5425b75ff2dd55c96eb51fe9f/aws_sam_translator-1.118.0.tar.gz"
    sha256 "117885ba599c6f890c3a5ed20d80dde2a2a3b8c5a784fa58fdccd8ae822f34ef"
  end

  resource "awscrt" do
    url "https://files.pythonhosted.org/packages/0c/c4/1f7c4161aa665b06ddb9c34acbe6b5ea8fc8bf72b78de474d65e6f494ca4/awscrt-0.38.0.tar.gz"
    sha256 "4a8423c4a76390c6e5c4f386e3e367dccdcf67d6d1a0bc1c59776bb14cdc2ad9"
  end

  resource "binaryornot" do
    url "https://files.pythonhosted.org/packages/86/72/4755b85101f37707c71526a301c1203e413c715a0016ecb592de3d2dcfff/binaryornot-0.6.0.tar.gz"
    sha256 "cc8d57cfa71d74ff8c28a7726734d53a851d02fad9e3a5581fb807f989f702f0"
  end

  resource "blinker" do
    url "https://files.pythonhosted.org/packages/21/28/9b3f50ce0e048515135495f198351908d99540d69bfdc8c1d15b73dc55ce/blinker-1.9.0.tar.gz"
    sha256 "b4ce2265a7abece45e7cc896e98dbebe6cead56bcf805a3d23136d145f5445bf"
  end

  resource "boto3" do
    url "https://files.pythonhosted.org/packages/aa/b8/149e2c2a599a6a3d3818bb7d9c30996be703d6bfc71b2bbe11b7c1a86ecc/boto3-1.44.5.tar.gz"
    sha256 "667b344e25d2bcbb7c42fcf6b92a07bb1d73ee9d6d12c3a7873ec4c490b6fb64"
  end

  resource "boto3-stubs" do
    url "https://files.pythonhosted.org/packages/72/30/edd5e2372c639d3c918ee6785f8b5d1dcbb2be43c0c6a2ebc984f1b26cf9/boto3_stubs-1.45.7.tar.gz"
    sha256 "f6afb3731150a6f9196d503fb0a8dd00eac6c27dfeef8d52269e65ee535263a0"
  end

  resource "botocore" do
    url "https://files.pythonhosted.org/packages/7a/a0/ae8430c1282830e1e8dc23f34f56b15325389fec8ee0e975b44513c1b576/botocore-1.44.23.tar.gz"
    sha256 "839b05f77d46b7c2fda003c7274ae55bc3751516ad6213b707abf1687c3a6f4b"
  end

  resource "botocore-stubs" do
    url "https://files.pythonhosted.org/packages/8c/7a/717e3dec2e4721f76621ddb397b4035ec1aff0c174b80f5c439512a352e9/botocore_stubs-1.43.126.tar.gz"
    sha256 "15b14ba9066f6eec50a5861407fede151b4395e986036c8d564f4b908835f820"
  end

  resource "cfn-lint" do
    url "https://files.pythonhosted.org/packages/10/7e/d9395fa56b9f0f014e9e319daca03dd53133abefc2451b85f06ae4dc61dc/cfn_lint-1.58.0.tar.gz"
    sha256 "ba02cd7f7e06c8bc160936051a03ec931af52943fcc9cc72ad2748caa0f2a103"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "chevron" do
    url "https://files.pythonhosted.org/packages/15/1f/ca74b65b19798895d63a6e92874162f44233467c9e7c1ed8afd19016ebe9/chevron-0.14.0.tar.gz"
    sha256 "87613aafdf6d77b6a90ff073165a61ae5086e21ad49057aa0e53681601800ebf"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/b9/2e/0090cbf739cee7d23781ad4b89a9894a41538e4fcf4c31dcdd705b78eb8b/click-8.1.8.tar.gz"
    sha256 "ed53c9d8990d83c2a27deae68e4ee337473f6330c040a31d4225c9574d16096a"
  end

  resource "cookiecutter" do
    url "https://files.pythonhosted.org/packages/92/03/f4c96d8fd4f5e8af0210bf896eb63927f35d3014a8e8f3bf9d2c43ad3332/cookiecutter-2.7.1.tar.gz"
    sha256 "ca7bb7bc8c6ff441fbf53921b5537668000e38d56e28d763a1b73975c66c6138"
  end

  resource "dateparser" do
    url "https://files.pythonhosted.org/packages/89/d9/d15e289b14dd41758bcc89ad41cab96647ed221e7d4fa8b0dc27bf089740/dateparser-1.5.1.tar.gz"
    sha256 "1c3d4a568b4f4d615adfc2945b54596adffc14f955c9b435030b5236226a4366"
  end

  resource "docker" do
    url "https://files.pythonhosted.org/packages/88/7f/731ff914b0255d3d065f45fd4e626d4b8c95dbcbaada049f337a6ac16410/docker-7.2.0.tar.gz"
    sha256 "cebb93773d334f778e023a7ee352a8d6e13ab1bd3b863a4d4a59dec897df43ac"
  end

  resource "flask" do
    url "https://files.pythonhosted.org/packages/26/00/35d85dcce6c57fdc871f3867d465d780f302a175ea360f62533f12b27e2b/flask-3.1.3.tar.gz"
    sha256 "0ef0e52b8a9cd932855379197dd8f94047b359ca0a78695144304cb45f87c9eb"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "itsdangerous" do
    url "https://files.pythonhosted.org/packages/9c/cb/8ac0172223afbccb63986cc25049b154ecfb5e85932587206f42317be31d/itsdangerous-2.2.0.tar.gz"
    sha256 "e0050c0b7da1eea53ffaf149c0cfbb5c6e2e2b69c4bef22c81fa6eb73e5f6173"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "jmespath" do
    url "https://files.pythonhosted.org/packages/d3/59/322338183ecda247fb5d1763a6cbe46eff7222eaeebafd9fa65d4bf5cb11/jmespath-1.1.0.tar.gz"
    sha256 "472c87d80f36026ae83c6ddd0f1d05d4e510134ed462851fd5f754c8c3cbb88d"
  end

  resource "jsonpatch" do
    url "https://files.pythonhosted.org/packages/39/ae/1d5af7d1a2ba1a9be989cada1bcf7789f5ddb7689899861c57518964e474/jsonpatch-1.49.tar.gz"
    sha256 "6cda5c2a85f8be92056a05122e57aedfe5e7580ff9e0c62624071cd5f45465cb"
  end

  resource "jsonpointer" do
    url "https://files.pythonhosted.org/packages/46/cb/2c3112a061a718d93866c2555dad1e9d53865e4703d0f3be550d252b277b/jsonpointer-3.12.tar.gz"
    sha256 "7a3dcc11b64053eaa9c549e85e413f8d40a075215f793a331bed9182a14251ae"
  end

  resource "jsonschema" do
    url "https://files.pythonhosted.org/packages/b3/fc/e067678238fa451312d4c62bf6e6cf5ec56375422aee02f9cb5f909b3047/jsonschema-4.26.0.tar.gz"
    sha256 "0c26707e2efad8aa1bfc5b7ce170f3fccc2e4918ff85989ba9ffa9facb2be326"
  end

  resource "jsonschema-specifications" do
    url "https://files.pythonhosted.org/packages/19/74/a633ee74eb36c44aa6d1095e7cc5569bebf04342ee146178e2d36600708b/jsonschema_specifications-2025.9.1.tar.gz"
    sha256 "b540987f239e745613c7a9176f3edb72b832a4ac465cf02712288397832b5e8d"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "mpmath" do
    url "https://files.pythonhosted.org/packages/e0/47/dd32fa426cc72114383ac549964eecb20ecfd886d1e5ccf5340b55b02f57/mpmath-1.3.0.tar.gz"
    sha256 "7a28eb2a9774d00c7bc92411c19a89209d5da7c4c9a9e227be8330a23a25b91f"
  end

  resource "mypy-boto3-apigateway" do
    url "https://files.pythonhosted.org/packages/fe/29/1ac1044c162c1cbbf59105020358828bbd43b51d5ff58adda16b808cd151/mypy_boto3_apigateway-1.45.0.tar.gz"
    sha256 "2b4afbd907a3eab9180d35631319ff53d5e3aa4b7e43a11c2d971433e789c260"
  end

  resource "mypy-boto3-cloudformation" do
    url "https://files.pythonhosted.org/packages/58/35/023b08555a159e0c31e521230dd3bb95a5890163fd52a8c0f69d0dfbdacc/mypy_boto3_cloudformation-1.45.4.tar.gz"
    sha256 "e4777e059ae79c60c717eda34405e1d4bc10f98ce937c9c742a0381d8190cf4b"
  end

  resource "mypy-boto3-ecr" do
    url "https://files.pythonhosted.org/packages/c1/7c/b858fff1ca38f7da29c0afa9153ec4fd473333a8f12ec88a8b74c4421d6b/mypy_boto3_ecr-1.45.0.tar.gz"
    sha256 "dd11b02ecfc115d414cd38378d92f9b8952b9a7b3393c6fb155cd3e832406757"
  end

  resource "mypy-boto3-iam" do
    url "https://files.pythonhosted.org/packages/2b/82/89f42992c41659c53bd15c4c3483dfb9a157d210e4a037ecf532cdd3c2f2/mypy_boto3_iam-1.45.3.tar.gz"
    sha256 "006e95eecbb157514232731153c038acc281b5e6526db67837288c20de35725c"
  end

  resource "mypy-boto3-kinesis" do
    url "https://files.pythonhosted.org/packages/6d/96/cd7e9f584c63514b632554c735333794843c75739e1e2710d389ace6c694/mypy_boto3_kinesis-1.45.0.tar.gz"
    sha256 "acb3ecc177cd9363d5bf01f611480c462df8412f4ce354c576b8a6f3ba52c0a3"
  end

  resource "mypy-boto3-lambda" do
    url "https://files.pythonhosted.org/packages/1a/75/b36a7745306a7557f41cc3cce243416d537c898cc922588f97fe216e54b8/mypy_boto3_lambda-1.45.2.tar.gz"
    sha256 "0d73372648c97795a2032a16451c8118eb871682273c522fa6ff0690a2f2e2ff"
  end

  resource "mypy-boto3-s3" do
    url "https://files.pythonhosted.org/packages/21/3c/640344406c49b13fc17ab8945003f18947c252cda963f0db82cae3790b01/mypy_boto3_s3-1.45.0.tar.gz"
    sha256 "6b9ec1ff8937e309160d4713094aad2a3d6e38363eaae709186ca36a14fbe7ec"
  end

  resource "mypy-boto3-schemas" do
    url "https://files.pythonhosted.org/packages/50/7a/9d96b15793f375faa6f1ee6a11ed2c892708a2068e0c55906fa13b54cda5/mypy_boto3_schemas-1.45.0.tar.gz"
    sha256 "6c1404acfa591787d04a0f452bc48a29e97ffe6cccdb2c6f5a54a77db1b23018"
  end

  resource "mypy-boto3-secretsmanager" do
    url "https://files.pythonhosted.org/packages/fc/3b/bd57e23bea9081ad826600abad47b281ed7b097165c64735dc49d52454d1/mypy_boto3_secretsmanager-1.45.0.tar.gz"
    sha256 "5b05725e6aa0be110734685ebea683b0d96bf780744632815a77d30aef0063f2"
  end

  resource "mypy-boto3-signer" do
    url "https://files.pythonhosted.org/packages/1c/76/2fe13debb0a34c6faa75003e59f51f9a72fa8a2b2e5053e2efe58cfee4e7/mypy_boto3_signer-1.45.0.tar.gz"
    sha256 "97beea3d53f3dcf2c709be7e374ccd43dc1b1b9fd67f0260b68691dfe81bd30c"
  end

  resource "mypy-boto3-sqs" do
    url "https://files.pythonhosted.org/packages/2c/cf/df88fedad639c4e929964def6dc2def218fbfeb9d4e4a0543202790f98b7/mypy_boto3_sqs-1.45.0.tar.gz"
    sha256 "32491ac636cd332aa1d44671932da544b39f04a948ae773e0de8c9685990fd19"
  end

  resource "mypy-boto3-stepfunctions" do
    url "https://files.pythonhosted.org/packages/12/95/8ea2bf0145cf828462c9349e1ca0701d1e205ac3ea61db4209e66c4965af/mypy_boto3_stepfunctions-1.45.0.tar.gz"
    sha256 "d7082dd96250ef396ff8c99359b2abc38d64dc969a0b122cbd5f4d9d36e4af4b"
  end

  resource "mypy-boto3-sts" do
    url "https://files.pythonhosted.org/packages/f2/51/e4a29ee91812db68dd87e4587984053db2b6ac8ff79f04475cfe6854f771/mypy_boto3_sts-1.45.0.tar.gz"
    sha256 "07ee2e3d7ab37fbda5a33028bea2bbe333143cdb289d95357da5f1b593dc48d9"
  end

  resource "mypy-boto3-xray" do
    url "https://files.pythonhosted.org/packages/19/2b/7c142e3a95ed0b0248dc4b1a31b198b1087ca500f915809faf6a4d939e7a/mypy_boto3_xray-1.45.0.tar.gz"
    sha256 "87b6c9276b2d52203b05b37f080fbd522c12ace226d3f95986ac05b9827d20c6"
  end

  resource "networkx" do
    url "https://files.pythonhosted.org/packages/dc/76/3af777226b63a5e64a6b36b1ec5855c14e2b94a37096d4760e595fc43511/networkx-3.7.tar.gz"
    sha256 "fd77a511bd90f39f3d016351345b52cf5319b813bdca01de3f755d3cca62e96a"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "pyopenssl" do
    url "https://files.pythonhosted.org/packages/3f/e8/7325d258199b159eb2c03fe32107533e2832e70e63f4fb88a6aa00023201/pyopenssl-26.4.0.tar.gz"
    sha256 "28dfcce0162b9211413e26dfbfdf1d24317fbeba18fc93c12400a1856b2a0bc7"
  end

  resource "python-dateutil" do
    url "https://files.pythonhosted.org/packages/66/c0/0c8b6ad9f17a802ee498c46e004a0eb49bc148f2fd230864601a86dcf6db/python-dateutil-2.9.0.post0.tar.gz"
    sha256 "37dd54208da7e1cd875388217d5e00ebd4179249f90fb72437e91a35459a0ad3"
  end

  resource "python-dotenv" do
    url "https://files.pythonhosted.org/packages/74/26/2fbeedb218a787a5eea551c7532cac4e009f83d689dd2faa0d0353473f86/python_dotenv-1.2.4.tar.gz"
    sha256 "f0d53e69935a851c0dcc78f3ab7aaccd8cabef0b92382b576b824212902873c0"
  end

  resource "python-slugify" do
    url "https://files.pythonhosted.org/packages/1a/79/e372831f1d0f467731876d01ce3ed7caa4377cc63ade39104ad655e2c116/python_slugify-9.2.1.tar.gz"
    sha256 "6fc4952279d6f757f4d1a3f4818a2a712d17aeaa38e5123a44bda56df81fe37c"
  end

  resource "pytz" do
    url "https://files.pythonhosted.org/packages/f5/b0/168030b0bfcc334cf09fa3313afdb888d892c8a0027324683d1de0ec277e/pytz-2026.6.tar.gz"
    sha256 "3b0fc2727707663d6e517936f444fd8a8b240f1fc32f4bf7ee03274245945284"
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

  resource "ruamel-yaml" do
    url "https://files.pythonhosted.org/packages/c7/3b/ebda527b56beb90cb7652cb1c7e4f91f48649fbcd8d2eb2fb6e77cd3329b/ruamel_yaml-0.19.1.tar.gz"
    sha256 "53eb66cd27849eff968ebf8f0bf61f46cdac2da1d1f3576dd4ccee9b25c31993"
  end

  resource "s3transfer" do
    url "https://files.pythonhosted.org/packages/47/f9/03a60ad391a66115dd45ffc4b34195d472db5722918aef9e097714fa05e4/s3transfer-0.19.5.tar.gz"
    sha256 "7678443a7355e24cf8ccd23626211aa95080518465c5a89e8b2e74e3989e40bb"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "six" do
    url "https://files.pythonhosted.org/packages/94/e7/b2c673351809dca68a0e064b6af791aa332cf192da575fd474ed7d6f16a2/six-1.17.0.tar.gz"
    sha256 "ff70335d468e7eb6ec65b95b99d3a2836546063f63acc5171de367e834932a81"
  end

  resource "sympy" do
    url "https://files.pythonhosted.org/packages/83/d3/803453b36afefb7c2bb238361cd4ae6125a569b4db67cd9e79846ba2d68c/sympy-1.14.0.tar.gz"
    sha256 "d3d3fe8df1e5a0b42f0e7bdf50541697dbe7d23746e894990c030e2b05e72517"
  end

  resource "text-unidecode" do
    url "https://files.pythonhosted.org/packages/ab/e2/e9a00f0ccb71718418230718b3d900e71a5d16e701a3dae079a21e9cd8f8/text-unidecode-1.3.tar.gz"
    sha256 "bad6603bb14d279193107714b288be206cac565dfa49aa5b105294dd5c4aab93"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/94/96/e07752635b98536177fa1f37671c8f3cdde2e724c6bcf6034b2cfb571565/tomlkit-0.15.1.tar.gz"
    sha256 "e25bbf38843005246210a12982776f27f99cb9be67160e14434d0c0d21ee1e97"
  end

  resource "types-s3transfer" do
    url "https://files.pythonhosted.org/packages/89/b2/4f2d72b5d234c81caa07dee688cacee2c8dc5bd793e9ae70a573f00d6425/types_s3transfer-0.19.3.tar.gz"
    sha256 "99422ef028a5f854cd92d1e72cf4208bd0569f68a87936ca02fb9f91a68cdcd3"
  end

  resource "tzdata" do
    url "https://files.pythonhosted.org/packages/7a/29/6a1391d31cd00ff9e927215a224a880e1e84e826b64ba80a499e51c074d8/tzdata-2026.6.tar.gz"
    sha256 "85d2cd9c09f81f0bb29db27759fc83af4f1e620efb814f8c5bf8b4cc4feece6d"
  end

  resource "tzlocal" do
    url "https://files.pythonhosted.org/packages/d8/89/2bd035df331499589fc92e59375c17c6cea6a500453b2c5f6a6ec9572825/tzlocal-5.4.5.tar.gz"
    sha256 "ba976898bad27945178c9ca25c222c19e322b30c10342b9f40b46714f70d2d5f"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  resource "watchdog" do
    url "https://files.pythonhosted.org/packages/4f/38/764baaa25eb5e35c9a043d4c4588f9836edfe52a708950f4b6d5f714fd42/watchdog-4.0.2.tar.gz"
    sha256 "b4dfbb6c49221be4535623ea4474a4d6ee0a9cef4a80b20c28db4d858b64e270"
  end

  resource "werkzeug" do
    url "https://files.pythonhosted.org/packages/a4/34/4dd12fc8bb7d61c91467ec3efe415ffa7d5456f799954b40c5bbaeae470e/werkzeug-3.1.9.tar.gz"
    sha256 "55ca7c70a75689be937aa27f8ff4b018f06ff4838fc73045560bf0f5a1291060"
  end

  resource "wheel" do
    url "https://files.pythonhosted.org/packages/d0/20/50ed6bdf27dec98b568a8ae25dc599f35baa3d9709f9e83fd1edb56b9a90/wheel-0.48.0.tar.gz"
    sha256 "94800765601e9171bf5d58d066e640662842bcedcbab982b2c90787a2c987322"
  end

  resource "aws-lambda-rie" do
    url "https://github.com/aws/aws-lambda-runtime-interface-emulator/archive/refs/tags/v1.38.tar.gz"
    sha256 "6f643377e85e78d75bdbe68217ec55c9774c9b90f4afa49c4efd292fd9a9d1f0"

    livecheck do
      url :url
    end
  end

  allow_network_access! :build

  def install
    ENV["AWS_CRT_BUILD_USE_SYSTEM_LIBCRYPTO"] = "1"
    ENV["AWS_CRT_BUILD_USE_SYSTEM_LIBS"] = "1"
    # Avoid overlinking to aws-c-* indirect dependencies
    ENV.append "LDFLAGS", "-Wl,-dead_strip_dylibs" if OS.mac?

    venv = virtualenv_create(libexec, python3, system_site_packages: false)
    venv.pip_install resources.reject { |r| %w[aws-lambda-rie cfn-lint].include?(r.name) }
    resource("cfn-lint").stage do
      # Allow Python 3.15
      # Upstream PR: https://github.com/aws-cloudformation/cfn-lint/pull/4764
      inreplace "pyproject.toml", 'requires-python = ">=3.10,<3.15"', 'requires-python = ">=3.10"'
      venv.pip_install Pathname.pwd
    end
    venv.pip_install_and_link buildpath, build_isolation: false

    generate_completions_from_executable(bin/"sam", shell_parameter_format: :click)

    # Rebuild pre-built binaries where source is available
    rapid_dir = venv.site_packages/"samcli/local/rapid"
    resource("aws-lambda-rie").stage do
      { "arm64" => "arm64", "x86_64" => "amd64" }.each do |arch, goarch|
        with_env(CGO_ENABLED: "0", GOOS: "linux", GOARCH: goarch) do
          output = rapid_dir/"aws-lambda-rie-#{arch}"
          rm(output)
          system "go", "build", "-buildvcs=false", *std_go_args(output:), "./cmd/aws-lambda-rie"
        end
      end
    end
  end

  test do
    output = shell_output("#{bin}/sam validate 2>&1", 1)
    assert_match "SAM Template Not Found", output

    assert_match version.to_s, shell_output("#{bin}/sam --version")
  end
end
