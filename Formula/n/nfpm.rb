class Nfpm < Formula
  desc "Simple deb and rpm packager"
  homepage "https://nfpm.goreleaser.com/"
  url "https://github.com/goreleaser/nfpm/archive/refs/tags/v2.49.1.tar.gz"
  sha256 "258a11f1ecf3f2c18d4ed2d9abdd335c698b44869cbbebe5142bf87d935851e1"
  license "MIT"
  head "https://github.com/goreleaser/nfpm.git", branch: "main"

  bottle do
    manifest_sha256 "cdc77d3accc4f0866d7c1861472762c4acc4c594b885b7b109a2aac55795c201"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "53797878a0412c252a5f7e1910eeddedb7fe096736f9820c8ba7cced974e89ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "53797878a0412c252a5f7e1910eeddedb7fe096736f9820c8ba7cced974e89ac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "53797878a0412c252a5f7e1910eeddedb7fe096736f9820c8ba7cced974e89ac"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c2a9bf69b23e24ab0caf8a4f0ee4d7ece0dbf5c4ec7d05cd37a18930e5632e03"
    sha256 cellar: :any,                 x86_64_linux:      "5d901b35e9fb9e2d704f1312b19e83cee23f702b2201b35afbe1fe61041b233c"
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
