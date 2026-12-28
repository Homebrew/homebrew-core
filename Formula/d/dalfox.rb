class Dalfox < Formula
  desc "XSS scanner and utility focused on automation"
  homepage "https://dalfox.hahwul.com"
  url "https://github.com/hahwul/dalfox/archive/refs/tags/v3.4.0.tar.gz"
  sha256 "52403695812c933e4f266e18fe41a76ff587ad8d432a5d893abbd8d8242d8fcd"
  license "MIT"
  head "https://github.com/hahwul/dalfox.git", branch: "main"

  bottle do
    manifest_sha256 "b19a7ca89ee8bbfaebf5831eefae161ccb9a17c7b07dc29fe44ab8c7f620b015"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5845f538a60c48c5ff45c5e414cda832add3faec56da408445b1556c57a53546"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e6dfa4ad2d88bc201fb43adfa899c1fd451f568cef2dc5019be8d176d84f14ac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f5235ee374bac00cad1d1aaa8f054e2e2aa357fdad3901166049202a043cdec7"
    sha256 cellar: :any,                 arm64_linux:       "25c83e82f0dea411abaa449650d4d1ce3890c5d4bdab14b23d10b7c4f2d035b7"
    sha256 cellar: :any,                 x86_64_linux:      "aa5f659ead14a403694b49ed362a8f7060a24e1982af81bd134c665c53481090"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dalfox -V 2>&1")

    url = "https://pentest-ground.com:4280/vulnerabilities/xss_r/"
    output = shell_output("#{bin}/dalfox scan \"#{url}\" 2>&1", 1)
    assert_match "scan completed", output
  end
end
