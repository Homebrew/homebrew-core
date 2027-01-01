class Nuclei < Formula
  desc "HTTP/DNS scanner configurable via YAML templates"
  homepage "https://docs.projectdiscovery.io/tools/nuclei/overview"
  url "https://github.com/projectdiscovery/nuclei/archive/refs/tags/v3.12.0.tar.gz"
  sha256 "5407ae8b0b2e797edecb915561a5e9dfea223f2d6461586edec52970b6894412"
  license "MIT"
  head "https://github.com/projectdiscovery/nuclei.git", branch: "dev"

  bottle do
    manifest_sha256 "633e4dd31aade254532ca2ac4f1916d919cf5a1513cf40866e790638d1fb74f7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "09fa1840dacce5e006ad4c87cbf8d5f1fe207dc60466b03e9f980e8004e300eb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7af3f233f46b42a48ffbd60d7dc1ac8449a73921a58ef4cabfdc2e386d4a9216"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "133d5173713f26f91957a589faab26070927db5c26d5343e51d14174b4c141be"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ae47f2917cd0fff082f672fc3b0138a5d0b5b9864011ce108e8306f9abdcee55"
    sha256 cellar: :any,                 x86_64_linux:      "51da9002e3d15c1f09a520ecd602ff04e20ac1f3c61f3a6cba772e1cb9961184"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/nuclei"
  end

  test do
    output = shell_output("#{bin}/nuclei -scan-all-ips -disable-update-check example.com 2>&1", 1)
    assert_match "No results found", output

    assert_match version.to_s, shell_output("#{bin}/nuclei -version 2>&1")
  end
end
