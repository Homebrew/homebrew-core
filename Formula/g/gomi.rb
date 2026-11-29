class Gomi < Formula
  desc "Functions like rm but with the ability to restore files"
  homepage "https://gomi.dev"
  url "https://github.com/babarot/gomi/archive/refs/tags/v1.12.0.tar.gz"
  sha256 "45012dc97f002879cd8d1d1e58e7c1bac825712e09ed954903d76931f282f379"
  license "MIT"
  head "https://github.com/babarot/gomi.git", branch: "main"

  bottle do
    manifest_sha256 "e3b005d083f8b6ca36adbafd5ba2ff1121acea7d397aa6a2670e5268917c78a1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "416fa5a868bdc132cc76995ba1e6c09becde7fb1834fe84d410c4e0ebb72e9a5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "416fa5a868bdc132cc76995ba1e6c09becde7fb1834fe84d410c4e0ebb72e9a5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "416fa5a868bdc132cc76995ba1e6c09becde7fb1834fe84d410c4e0ebb72e9a5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "977e29acb5dd8bc40a68793aea06cabdc15324e539afb9e0b63c2a1b107bbc2f"
    sha256 cellar: :any,                 x86_64_linux:      "c7f5842422422ea1a7492e9357d851b10b82e6dedfb24cfac8399cd816c693f1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=v#{version}
      -X main.revision=#{tap.user}
      -X main.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    ENV["TMPDIR"] = testpath

    # Create a trash directory
    mkdir ".gomi"

    assert_match version.to_s, shell_output("#{bin}/gomi --version")

    (testpath/"trash").write <<~TEXT
      Homebrew
    TEXT

    # Restoring is done in an interactive prompt, so we only test deletion.
    assert_path_exists testpath/"trash"
    system bin/"gomi", "trash"
    refute_path_exists testpath/"trash"
  end
end
