class Witr < Formula
  desc "Why is this running?"
  homepage "https://github.com/pranshuparmar/witr"
  url "https://github.com/pranshuparmar/witr/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "cca75c768d15d535302ddfb7caaf2932a06f2a791718b0c126468844f9635ef5"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "d3af35edef3f673a3db14d0d78b82328dee1851a1b430af96e2e870e6875c9ce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "acdfe84477cce4ee90be7e41e945a776b7524aa326643db2cf716223a4502bef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "acdfe84477cce4ee90be7e41e945a776b7524aa326643db2cf716223a4502bef"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "acdfe84477cce4ee90be7e41e945a776b7524aa326643db2cf716223a4502bef"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a2477d25d758ea9a872248a36f107fd4bbda66c528ad548f3a71793dddcc5aad"
    sha256 cellar: :any,                 x86_64_linux:      "3c9b3e59d491691bc877d5e550c6e7ea5044c027a3ffa71972e4eccd17f24a61"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version} -X main.commit=#{tap.user} -X main.buildDate=#{time.iso8601}"), "./cmd/witr"
    generate_completions_from_executable(bin/"witr", "completion")
    man1.install "docs/cli/witr.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/witr --version")
    assert_match "process 99999999 does not exist", shell_output("#{bin}/witr --pid 99999999 2>&1", 2)
  end
end
