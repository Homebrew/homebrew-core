class Lazygit < Formula
  desc "Simple terminal UI for git commands"
  homepage "https://github.com/jesseduffield/lazygit/"
  url "https://github.com/jesseduffield/lazygit/archive/refs/tags/v0.67.0.tar.gz"
  sha256 "759a1dc5163db5ce86dbeff9eb5b9bd9c38304ba65e9e6733af533f1671f07fd"
  license "MIT"
  head "https://github.com/jesseduffield/lazygit.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "995149c0cf5dcce0d5d80f152277b37a47fac3c6f1bbcb96a9bdbdc8e8a8255b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d8f0fe3f02ebea621901413e6dc9b103ab31e34d21519ca4065168faa6539b09"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d8f0fe3f02ebea621901413e6dc9b103ab31e34d21519ca4065168faa6539b09"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d8f0fe3f02ebea621901413e6dc9b103ab31e34d21519ca4065168faa6539b09"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4e1967ed69f7ddaed756e480a762e520287031445b77068a411a15d7f2ebf570"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5f833fa6c246c84d58f160ffbb7db27f3118b19eb84210a04d1413f19666b19f"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"
    ldflags = "-X main.version=#{version} -X main.buildSource=#{tap.user}"
    system "go", "build", "-mod=vendor", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"lazygit", "completion", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lazygit -v")

    system "git", "init", "--initial-branch=main"

    s = testpath/"test.txt"
    with_test_process(bin/"lazygit", "-l", out: s.to_s, err: [:child, :out]) do
      sleep 2
      assert_match "Log file does not exist. Run `lazygit --debug` first to create the log file", s.read
    end
  end
end
