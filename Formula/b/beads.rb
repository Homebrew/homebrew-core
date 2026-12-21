class Beads < Formula
  desc "Memory upgrade for your coding agent"
  homepage "https://github.com/gastownhall/beads"
  url "https://github.com/gastownhall/beads/archive/refs/tags/v1.4.1.tar.gz"
  sha256 "2a2ea26227dff2a431c2da82adfb39dcdd3cccc4d83f8c42b4dac428f13e2f06"
  license "MIT"
  compatibility_version 1
  head "https://github.com/gastownhall/beads.git", branch: "main"

  bottle do
    manifest_sha256 "99997e5997f92e90ef32969958ae9ba8235f4700476c6f71de99312ae93e6c15"
    sha256 cellar: :any, arm64_golden_gate: "3a129f35a45d3cfa8ee179d65b5e8393de63b9d5f1b28ee699100ca60c9d23d1"
    sha256 cellar: :any, arm64_tahoe:       "52b29eea48b4f1bf46d38ae96216ed67da753af982f556e8e054bcfdc60cc333"
    sha256 cellar: :any, arm64_sequoia:     "844e94e8286b929b3d1e0b783a451c9ec6cc0391291b0a25dae25dbc3a22b218"
    sha256 cellar: :any, arm64_linux:       "ea7d4790cf3c5431b74c692b436fa721028b6dcd50aa9fea173e6a7c68f8b15c"
    sha256 cellar: :any, x86_64_linux:      "3976de5a5a3a0750dc2685db036187f3c4d6896da2c8f628d3bb462896ac326b"
  end

  depends_on "go" => :build
  depends_on "dolt"
  depends_on "icu4c@79"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    if OS.linux? && Hardware::CPU.arm64?
      ENV["CGO_ENABLED"] = "1"
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV.append "GOFLAGS", "-buildmode=pie"
    end

    revision = build.head? ? "HEAD" : "v#{version}"
    ldflags = %W[
      -X main.Version=#{version}
      -X main.Build=#{tap.user}
      -X main.Branch=#{revision}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/bd"
    bin.install_symlink "beads" => "bd"

    generate_completions_from_executable(bin/"bd", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bd --version")

    system bin/"bd", "init", "--prefix", "homebrew-beads", "--non-interactive", "--stealth"
    system bin/"bd", "setup", "claude"
    assert_path_exists testpath/"CLAUDE.md"
    assert_path_exists testpath/".beads/config.yaml"

    output = shell_output("#{bin}/bd --db #{testpath}/.beads/dolt info")
    assert_match "Beads Database Information", output
    assert_match "Issue Count: 0", output
  end
end
