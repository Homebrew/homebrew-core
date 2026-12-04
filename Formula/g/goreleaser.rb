class Goreleaser < Formula
  desc "Deliver Go binaries as fast and easily as possible"
  homepage "https://goreleaser.com/"
  url "https://github.com/goreleaser/goreleaser.git",
      tag:      "v2.20.4",
      revision: "b642cc30205254c46a1caed3d24668acfef3a3e0"
  license "MIT"
  head "https://github.com/goreleaser/goreleaser.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "9d5d435d1c57d93dda8a45c52bdafd43cbae209a07acd026a73538b2025e8864"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3ae513a389eaf1df087e970806411a1e3d0ca2f7fa0afe91a3c5c167e050491b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9efbc98d15077ccb920cc6e1f7463086f308bb1866b17a341692f02f034c8867"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "562a328c7519a7af04c04723f416258bbc1efe9f18346ef39f042bbbcabc9715"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ad3d87aaf588597afcad9d9d0df7c23199069f760cb7737d6e1d836602096422"
    sha256 cellar: :any,                 x86_64_linux:      "51aa0ddd1254451dbb6f0e7311a278ab4c37d59862314c457df407a1432ba2cc"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)

    generate_completions_from_executable(bin/"goreleaser", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/goreleaser -v 2>&1")
    assert_match "thanks for using GoReleaser!", shell_output("#{bin}/goreleaser init --config=.goreleaser.yml 2>&1")
    assert_path_exists testpath/".goreleaser.yml"
  end
end
