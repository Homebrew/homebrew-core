class Httpx < Formula
  desc "Fast and multi-purpose HTTP toolkit"
  homepage "https://github.com/projectdiscovery/httpx"
  url "https://github.com/projectdiscovery/httpx/archive/refs/tags/v1.13.1.tar.gz"
  sha256 "5328233f37ca60c7078a9113f43794ada660b7af76b3db59d5d29c917923a5c0"
  license "MIT"
  head "https://github.com/projectdiscovery/httpx.git", branch: "dev"

  bottle do
    manifest_sha256 "95edad3fc649e8abd935428b6afbe9335db1ffadaa1080f17d5145072145742d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a4be0470f5a74b5b881d652d6091d03c20e8f4cfccda90ea2482e481752e7811"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b566e3afd298b8c6cc60413f7400d92b8a0a647a2df72fa0251f0a37c33c829c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5f6e428beb90cd2ae3664f6d1d8e28361bb49f3943ff7338b261ca1db43303ae"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7a67dd9e573d70e0475c4001be6c975c92825b5c9a31c239102d4cb344d70903"
    sha256 cellar: :any,                 x86_64_linux:      "4d7eff1de22a6e60d3fd0ef9172e2de9b68accad4c525d7bbc9fde9d8b82e906"
  end

  depends_on "go" => :build

  # `test do` block probes example.org
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/httpx"
  end

  test do
    output = JSON.parse(shell_output("#{bin}/httpx -silent -title -json -u example.org"))
    assert_equal 200, output["status_code"]
    assert_equal "Example Domain", output["title"]
  end
end
