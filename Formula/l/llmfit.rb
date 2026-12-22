class Llmfit < Formula
  desc "Find what models run on your hardware"
  homepage "https://github.com/AlexsJones/llmfit"
  url "https://static.crates.io/crates/llmfit/llmfit-1.1.26.crate"
  sha256 "47fec24fb45ad35ccd2fbd8e1fd2da1b64bdba4f27f45213287569b9ea8d72fc"
  license "MIT"
  head "https://github.com/AlexsJones/llmfit.git", branch: "main"

  bottle do
    manifest_sha256 "9bfb3efd35005cf011973b8e2014d5eb8c178c652fb78164de459fb44e623afa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c45108cbae8c4fbd67956545cf0be605c741c0cd1c1b9f407a1637bfaac3e96c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "30e38e974689ae4c8c89ed3dc9757655bab29d0c2a16edfc9391591b2d08d653"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c22516784ec2a2befe407b82bc0aa02aa7e4148e10250d9ca2a636b269ae9870"
    sha256 cellar: :any,                 arm64_linux:       "cdd178d9979bacde0e25473698c896844a994fcbffdb348e5230ff825a57631e"
    sha256 cellar: :any,                 x86_64_linux:      "8360b7cccaa9ec77fcd778578dd738cabbf941d42a01fc8c0e94bbf3f0909ddb"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", "--locked"
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/llmfit --version")
    assert_match(/Found \d+ model\(s\)/i, shell_output("#{bin}/llmfit search llama"))
  end
end
