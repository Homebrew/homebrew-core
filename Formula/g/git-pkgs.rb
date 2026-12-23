class GitPkgs < Formula
  desc "Track package dependencies across git history"
  homepage "https://git-pkgs.dev"
  url "https://github.com/git-pkgs/git-pkgs/archive/refs/tags/v0.23.0.tar.gz"
  sha256 "8923eec50386eaa6e02a7ea8a3efa3bd5e4bc99501b3938ecfc2bdd9ae38d738"
  license "MIT"
  head "https://github.com/git-pkgs/git-pkgs.git", branch: "main"

  bottle do
    manifest_sha256 "ae5a6a8d70aafb40d1b15159a98fcd24d99998e05dd9c094b0a083722b4cbeef"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e3aaed52269be1b08ed276475a83718f12c9df8b798d82864c0623e3b1fc3199"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e3aaed52269be1b08ed276475a83718f12c9df8b798d82864c0623e3b1fc3199"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e3aaed52269be1b08ed276475a83718f12c9df8b798d82864c0623e3b1fc3199"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dad1bc1725a5a6ecade884506b3c2d690876143f9d36114672cb47ed2270fcee"
    sha256 cellar: :any,                 x86_64_linux:      "0ab00f6b1567e8485b5b825c38b8fb7513f78cf9593b9f71e9900ea92d122d19"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/git-pkgs/git-pkgs/cmd.version=#{version}
      -X github.com/git-pkgs/git-pkgs/cmd.commit=HEAD
      -X github.com/git-pkgs/git-pkgs/cmd.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)

    system "go", "run", "scripts/generate-man/main.go"
    man1.install Dir["man/*.1"]

    generate_completions_from_executable(bin/"git-pkgs", "completion")
  end

  test do
    system "git", "init"
    File.write("package.json", '{"dependencies":{"lodash":"^4.17.21"}}')
    system bin/"git-pkgs", "diff-file", "package.json", "package.json"
    assert_match version.to_s, shell_output("#{bin}/git-pkgs --version")
  end
end
