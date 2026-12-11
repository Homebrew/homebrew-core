class PolicySentry < Formula
  include Language::Python::Virtualenv

  desc "Generate locked-down AWS IAM Policies"
  homepage "https://policy-sentry.readthedocs.io/en/latest/"
  url "https://files.pythonhosted.org/packages/87/fb/1d8cd9672d757481f6ffbdb18ca92d628d8d2b08cbf1829a1c4d700bc1ab/policy_sentry-0.15.2.tar.gz"
  sha256 "6e16f059dde400c856815be9368052102993499e66754207f9a9a1cdcf996dd2"
  license "MIT"
  revision 5
  head "https://github.com/salesforce/policy_sentry.git", branch: "master"

  bottle do
    manifest_sha256 "f284d45f6fa315104d2986de311e4048e511f8eec159182e0dfadb78863bd23c"
    sha256 cellar: :any, arm64_golden_gate: "76acad12031039fb7aebd061051f35376629888210ccf0f7ca36463754e8c338"
    sha256 cellar: :any, arm64_tahoe:       "52120ffdbd7b296218b2f782709cf12e3a17d9cefb012bdc77e48428b2acd5da"
    sha256 cellar: :any, arm64_sequoia:     "683e41c95c7f723f99bbb3d62a1d77dbf3413d2fd7431bb528eddf6c31b3edb1"
    sha256 cellar: :any, arm64_linux:       "70b253b88426a2eda5eed77897b3a201e3317d785de9575b2b111ec5c942aa4c"
    sha256 cellar: :any, x86_64_linux:      "55dd9ae0fb51e971d37f1609d59489c0035687a28b7013a4db5b1a0323aee43b"
  end

  depends_on "rust" => :build # for meteorjson
  depends_on "certifi" => :no_linkage
  depends_on "libyaml"
  depends_on "python@3.15"

  pypi_packages exclude_packages: %w[certifi orjson],
                extra_packages:   "meteorjson"

  resource "beautifulsoup4" do
    url "https://files.pythonhosted.org/packages/43/65/318323f98dbee45d42dff61d8f047181bc6f2268a9068cfad035a46be5af/beautifulsoup4-4.15.0.tar.gz"
    sha256 "288e3ca7d54b06f2ac191970bc275c1939cb46d450b255bf6718b04aa37ab4f7"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/7b/f2/49de8a3ad60ecb57466235a74f9446cf644604ae187b9d8bde736ba95a62/idna-3.21.tar.gz"
    sha256 "13c8b14853c5c336eaab526f3390817e9c8fcd8fa175abdd1a7480a5c94f99cb"
  end

  resource "meteorjson" do
    url "https://files.pythonhosted.org/packages/6b/5f/a1672c32245cba237bbd77c2fafbb07ca50fd5330c1268c694259ddbc947/meteorjson-3.13.0.tar.gz"
    sha256 "0e88f4df859e88580cda521e9c84a22260f35cddd94fe9be91b2938e6ba35cdd"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "schema" do
    url "https://files.pythonhosted.org/packages/fb/2e/8da627b65577a8f130fe9dfa88ce94fcb24b1f8b59e0fc763ee61abef8b8/schema-0.7.8.tar.gz"
    sha256 "e86cc08edd6fe6e2522648f4e47e3a31920a76e82cce8937535422e310862ab5"
  end

  resource "soupsieve" do
    url "https://files.pythonhosted.org/packages/0c/68/ea74670eae744f7da505778c4e555dbd7b59bf4458342f56fded9fac09f0/soupsieve-4.1.4.tar.gz"
    sha256 "9f12cb9fabef3bbde8eea07539412512960fe2320d67834b3c5be71d9aea522f"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/e3/05/b17359e1cefb4f909b5e40b1b90a496d987258916dbbf88e842c729f510e/urllib3-2.8.0.tar.gz"
    sha256 "63bf2ead4c879426ebf22ef2a781eeb4aa3b4ae798a0435506f8687fd5bb9b63"
  end

  # orjson has unpatched critical vulnerabilities, so we use its fork meteorjson instead.
  # https://blog.trailofbits.com/2026/12/10/unpatched-critical-vulnerabilities-in-orjson/
  # TODO: This is only a stopgap measure. Check if upstream has mitigated this.
  patch do
    file "Patches/policy_sentry/no-orjson.patch"
    type :unofficial
    resolves "CVE-2026-111182", "CVE-2026-111186", "CVE-2026-111189",
             "CVE-2026-120505", "CVE-2026-120506"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources

    generate_completions_from_executable(bin/"policy_sentry", shell_parameter_format: :click)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/policy_sentry --version")

    test_file = testpath/"policy_sentry.yml"
    output = shell_output("#{bin}/policy_sentry create-template -o #{test_file} -t actions")
    assert_match "write-policy template file written to: #{test_file}", output
    assert_match "mode: actions", test_file.read
  end
end
