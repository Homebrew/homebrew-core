class Beads < Formula
  desc "Memory upgrade for your coding agent"
  homepage "https://github.com/gastownhall/beads"
  url "https://github.com/gastownhall/beads/archive/refs/tags/v1.4.2.tar.gz"
  sha256 "4db31daa984c3cb5c8f7ef35b29439d1f7b002f778948cf1fc278b18f8db938f"
  license "MIT"
  compatibility_version 1
  head "https://github.com/gastownhall/beads.git", branch: "main"

  bottle do
    manifest_sha256 "d44b730f9c9b4f48f9d712a383148e707891bc1e84712125c72372be0f15518e"
    sha256 cellar: :any, arm64_golden_gate: "cff65b3ab45c8816aacb98eb6be15653e911256a4850a05147a3afbb35a89372"
    sha256 cellar: :any, arm64_tahoe:       "6a4357ec17fb72a5d8b72b973b0bb18deb7fd6f55774e2dff35f525d76f3619b"
    sha256 cellar: :any, arm64_sequoia:     "42ba2cc2a9915e6d586b512c1b2711a2e849aed38c056d678ef7c280ca222725"
    sha256 cellar: :any, arm64_linux:       "4193d66667ebe1ffd79703b97d3ea926cdd5c8890da290d8a2f219822b1757ca"
    sha256 cellar: :any, x86_64_linux:      "5d9a78757f212455913028d075be11bec466caf0f24e68391f27132ad46a3fb3"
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
