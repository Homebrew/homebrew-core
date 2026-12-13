class Nfpm < Formula
  desc "Simple deb and rpm packager"
  homepage "https://nfpm.goreleaser.com/"
  url "https://github.com/goreleaser/nfpm/archive/refs/tags/v2.49.2.tar.gz"
  sha256 "4dccd4f5484519ba1d8ce0db4b22351a349be9f6fc56e1f74c629ad6da9aed45"
  license "MIT"
  head "https://github.com/goreleaser/nfpm.git", branch: "main"

  bottle do
    manifest_sha256 "b9280f037b1fecd650174d1e968f55a0aaac0c63f6e1b5c02048d953241de992"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "89fce9c50a8f4cbbc26cf0e4cdfc47220f21f8e718b15e27ea02af5901c37a6c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "89fce9c50a8f4cbbc26cf0e4cdfc47220f21f8e718b15e27ea02af5901c37a6c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "89fce9c50a8f4cbbc26cf0e4cdfc47220f21f8e718b15e27ea02af5901c37a6c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e6e03f511fe03e3c644a5db2afe59915eac1ea7277406487139310cce57926a0"
    sha256 cellar: :any,                 x86_64_linux:      "6067429f7e9cddc2397a7368cd9577603cc1fab41a5c693eed403ce17d9c3285"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=v#{version}"), "./cmd/nfpm"

    generate_completions_from_executable(bin/"nfpm", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nfpm --version 2>&1")

    system bin/"nfpm", "init"
    assert_match "This is an example nfpm configuration file", File.read(testpath/"nfpm.yaml")

    # remove the generated default one
    # and use stubbed one for another test
    File.delete(testpath/"nfpm.yaml")
    (testpath/"nfpm.yaml").write <<~YAML
      name: "foo"
      arch: "amd64"
      platform: "linux"
      version: "v1.0.0"
      section: "default"
      priority: "extra"
    YAML

    system bin/"nfpm", "pkg", "--packager", "deb", "--target", "."
    assert_path_exists testpath/"foo_1.0.0_amd64.deb"
  end
end
