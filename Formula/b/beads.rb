class Beads < Formula
  desc "Memory upgrade for your coding agent"
  homepage "https://github.com/gastownhall/beads"
  url "https://github.com/gastownhall/beads/archive/refs/tags/v1.5.1.tar.gz"
  sha256 "33c497d0749c2ab626c7cfbecccf27e67050001d969805d9750bf3e66473ae49"
  license "MIT"
  compatibility_version 1
  head "https://github.com/gastownhall/beads.git", branch: "main"

  bottle do
    manifest_sha256 "050eb8f7d402986268240fa8dc6f88f6be89131d72193de66585992365f5a1d9"
    sha256 cellar: :any, arm64_golden_gate: "16ac7fa6ca67c689234877797a74ec77be58bf8b28975f2c917cc2eba6356d79"
    sha256 cellar: :any, arm64_tahoe:       "28c9b70323428922d2c4c74f8e0793496c30bbe8e90055be4c9a3dbf861e8f22"
    sha256 cellar: :any, arm64_sequoia:     "becaed5bd31038dfefede3dc12fb4e5b5e72fff8177f572e683c0acb1066c92e"
    sha256 cellar: :any, arm64_linux:       "ef986a737690f7be42a9c1d03f353a5251388468d854e0784a37427903075b77"
    sha256 cellar: :any, x86_64_linux:      "eccef1a0d95d6c9d3fade7a973ca4be9ffdc5b5660e5280ae0a4d76aec7be38a"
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
