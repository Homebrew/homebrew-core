class Beads < Formula
  desc "Memory upgrade for your coding agent"
  homepage "https://github.com/gastownhall/beads"
  url "https://github.com/gastownhall/beads/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "6894c1663886dfad7c55afca1ce2c1120344b88c4d8a3000637c602332ed0b69"
  license "MIT"
  compatibility_version 1
  head "https://github.com/gastownhall/beads.git", branch: "main"

  bottle do
    manifest_sha256 "3f8a3c8a32de10d64189671d87f379e90726dff8d8ce7ca6e5cad95bbbcfc95b"
    sha256 cellar: :any, arm64_golden_gate: "32b0bcec2171b0782db699f7231b3f9cc5901acd7821a0b99de6e5fdb5b4f541"
    sha256 cellar: :any, arm64_tahoe:       "31084d8aef7d61f53037b1954c53eba417d4948d0f5472221e6960271e1b4cf4"
    sha256 cellar: :any, arm64_sequoia:     "62c7bd790410dc8f6a8286cc8c1bdcc25d6a86b5ea8967a5e7a595393d37e25e"
    sha256 cellar: :any, arm64_linux:       "6a5b12bb21f5515343d3258ae9841ff2464a983605b14edb7e3f160f59e5dd4a"
    sha256 cellar: :any, x86_64_linux:      "0abdac7bf9103dcf626903652217287ba361c050c130f243bc67987cee818ff2"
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
