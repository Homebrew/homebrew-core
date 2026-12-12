class Lazygit < Formula
  desc "Simple terminal UI for git commands"
  homepage "https://github.com/jesseduffield/lazygit/"
  url "https://github.com/jesseduffield/lazygit/archive/refs/tags/v0.68.0.tar.gz"
  sha256 "aca5ce2875c11c9933b50c3858299893848cbdb140100d26481303a6cda8822f"
  license "MIT"
  head "https://github.com/jesseduffield/lazygit.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e016e02e035ade81ede36b402284396bca61d40b68fc118232a4cbfdfae63f1a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d59e2ae6ae9767aa001289d7a46da58ba8c5619eee9a7671c0a5f40ac6d84fbf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d59e2ae6ae9767aa001289d7a46da58ba8c5619eee9a7671c0a5f40ac6d84fbf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d59e2ae6ae9767aa001289d7a46da58ba8c5619eee9a7671c0a5f40ac6d84fbf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ba8167b7b23144c42a47a5026149d4ac062408f5b2148e8b0de904c497b984b3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7ae754d9ae728e14fa3ccef6ac0ce3b3047024ae78348a31b75c3056a0b1168b"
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
