class CodecovCli < Formula
  include Language::Python::Virtualenv

  desc "Codecov's command-line interface"
  homepage "https://cli.codecov.io/"
  url "https://files.pythonhosted.org/packages/62/ab/4335c81d5c1597ac3dd67ae5da3a0bb5888ba48755c577c904acc517d951/codecov_cli-11.4.0.tar.gz"
  sha256 "6b11b7f86f9b6280582e93288f855a717e521c5020eaa15227cc6e7e559f23a5"
  license "Apache-2.0"
  head "https://github.com/codecov/codecov-cli.git", branch: "main"

  bottle do
    manifest_sha256 "3163b3791bcdffa6d3bec6ae3629593d6bb9cb8b2e0317344615b0ae5d750a13"
    sha256 cellar: :any, arm64_golden_gate: "da6eb033d590797b0e2508771ddbcd2034f208747c33f37784d38b991fb7161d"
    sha256 cellar: :any, arm64_tahoe:       "68f920bb9b75b8b6a42b5c67b39c5a74ca4a24438d8aa84f97629a5a5b537caf"
    sha256 cellar: :any, arm64_sequoia:     "e188b53d7abbea7d63ed4797f61a5e486d5f48aa714a1be4504a896564026cb4"
    sha256 cellar: :any, arm64_linux:       "4df982603b0f6d5ec73b300640d2557592226c60594ecb278cd5ad00ccbfb228"
    sha256 cellar: :any, x86_64_linux:      "c54395a415689bfcbd4c332ab348ee0a6384953da975b4646aaa121ca67fed39"
  end

  depends_on "rust" => :build
  depends_on "certifi" => :no_linkage
  depends_on "libyaml"
  depends_on "python@3.15"

  pypi_packages exclude_packages: "certifi"

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/60/6c/8ca2efa64cf75a977a0d7fac081354553ebe483345c734fb6b6515d96bbc/click-8.2.1.tar.gz"
    sha256 "27c491cc05d968d271d5a1db13e3b5a184636d9d930f148c50b038f0d0646202"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "ijson" do
    url "https://files.pythonhosted.org/packages/75/61/4066af787ed25bfca02c3edd2d7fd489b1b5ca27b54b400b187e5f2865e7/ijson-3.6.0.tar.gz"
    sha256 "ec8f9265524e724905ecf00bdd061c374baaa8d5045ef50425695fb06efb45f5"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "sentry-sdk" do
    url "https://files.pythonhosted.org/packages/e7/e1/9c0a6e8450d3ecd14f20685d777bef7b6b4a749b0b5bdfaa2320b03fb16e/sentry_sdk-2.78.0.tar.gz"
    sha256 "225c677475350236a42a8ba4207b9635728ced91030fb3becfdc111dfbd1db97"
  end

  resource "test-results-parser" do
    url "https://files.pythonhosted.org/packages/e4/bd/ee2278f92c6fdee1490c9dacd3ab5d6cdf61a26de988465723f52c17fb03/test_results_parser-0.6.1.tar.gz"
    sha256 "5ea92dc7ae84bd89e9c3fc375317d85c981f9d139c3cca1b0afe16d96e34e7f6"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  allow_network_access! :build

  def install
    # TODO: Remove when test-results-parser supports Python 3.15: https://github.com/codecov/test-results-parser/issues/97
    ENV["PYO3_USE_ABI3_FORWARD_COMPATIBILITY"] = "1"

    virtualenv_install_with_resources

    generate_completions_from_executable(bin/"codecovcli", shell_parameter_format: :click)
  end

  test do
    assert_equal "codecovcli, version #{version}\n", shell_output("#{bin}/codecovcli --version")

    system libexec/"bin/python", "-c", <<~PYTHON
      from test_results_parser import Outcome, parse_junit_xml

      result = parse_junit_xml(b'<testsuite name="example"><testcase name="success" time="0.1"/></testsuite>')
      assert len(result.testruns) == 1
      assert result.testruns[0].name == "success"
      assert result.testruns[0].outcome == Outcome.Pass
    PYTHON

    (testpath/"coverage.json").write <<~JSON
      {
        "meta": { "format": 2 },
        "files": {},
        "totals": {
          "covered_lines": 0,
          "num_statements": 0,
          "percent_covered": 100,
        }
      }
    JSON

    output = shell_output("#{bin}/codecovcli do-upload --commit-sha=mocksha --dry-run 2>&1")
    assert_match "Found 1 coverage files to report", output
    assert_match "Upload queued for processing complete", output
  end
end
