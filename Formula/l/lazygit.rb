class Lazygit < Formula
  desc "Simple terminal UI for git commands"
  homepage "https://github.com/jesseduffield/lazygit/"
  url "https://github.com/jesseduffield/lazygit/archive/refs/tags/v0.69.0.tar.gz"
  sha256 "d937c3029bdfd26f2d9612ea978c29d035393f7b43298bdbdf136b92f4ab24c0"
  license "MIT"
  head "https://github.com/jesseduffield/lazygit.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "77c41d5c8060a00e2162707e18c41394a6f4d8a0e5506220253569b8864734bc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7ae18ee6f58bf403263560215416b977f9012a3ba47272dbb22333e78e0d12fb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7ae18ee6f58bf403263560215416b977f9012a3ba47272dbb22333e78e0d12fb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7ae18ee6f58bf403263560215416b977f9012a3ba47272dbb22333e78e0d12fb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f2d936bef4da5c00d480f1491dce0b0f80b42db5f18114134884efb081a83370"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ba6a3fb6a49dd020c1c5696ea2c6a5142c8b4aa949ef33fe9a5ab78905870576"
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
