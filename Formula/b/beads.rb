class Beads < Formula
  desc "Memory upgrade for your coding agent"
  homepage "https://github.com/gastownhall/beads"
  url "https://github.com/gastownhall/beads/archive/refs/tags/v1.5.0.tar.gz"
  sha256 "1cd90e342d1f59ba122199276e16d75ab7b4efc29c7dbe9427d32efcc559e41e"
  license "MIT"
  compatibility_version 1
  head "https://github.com/gastownhall/beads.git", branch: "main"

  bottle do
    manifest_sha256 "9f74834b8fa5db475dcd0eb7fcf8c51fab39cec162a3dd3484d091297694f933"
    sha256 cellar: :any, arm64_golden_gate: "ccb26a7a347a389cf0c6d8da64fe4a8d7896d7df7979839340a410a50c434fb8"
    sha256 cellar: :any, arm64_tahoe:       "53daf27b11d162c50874e5da4472ac7d7e7fdd2bcaa711085423964b452cfb7e"
    sha256 cellar: :any, arm64_sequoia:     "912bbac684f80cb3cd0ecee0686e2995e3fb7b8e154b8d77252535fe47b90e5d"
    sha256 cellar: :any, arm64_linux:       "45cf70dd916263914d40eca018577849304af164aeebe4eb8394a38928c20cd1"
    sha256 cellar: :any, x86_64_linux:      "f845abe1dd6edc041bc2ed3dde040d3473c6c6e65df03962287ca6d94704d6e0"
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
