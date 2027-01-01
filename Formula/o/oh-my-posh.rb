class OhMyPosh < Formula
  desc "Prompt theme engine for any shell"
  homepage "https://ohmyposh.dev"
  url "https://github.com/JanDeDobbeleer/oh-my-posh/archive/refs/tags/v33.7.1.tar.gz"
  sha256 "e7c60452032ea4b9ca66e04f782f58b1db4bf3023c37976593589e0345300138"
  license "MIT"
  head "https://github.com/JanDeDobbeleer/oh-my-posh.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "cccccd38448a9df15db11e792c352668c013252d741a95cb27e2407e54380289"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a96afd1e607f0f7bf94a88a21fc79f88319ae43bcc948553bf24c03faa87b021"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7d046b4776b4c5454b056deda63bddbe59b75218b89490cdcd0c35acefef661c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e0a85b5b8e037b9996a2aeb645cf66b924abbc7c83af1b5f268dbedb6404f407"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "37fe775199437ebeabb3475efb2cad03209144ff1ef1884ad2d3074e0117c458"
    sha256 cellar: :any,                 x86_64_linux:      "9709e30f32c81bb03190b089f2f06d78e33c781b6f43a824b92633456eb4b70b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "src"
  end

  def install
    ldflags = %W[
      -X github.com/jandedobbeleer/oh-my-posh/src/build.Version=#{version}
      -X github.com/jandedobbeleer/oh-my-posh/src/build.Date=#{time.iso8601}
    ]

    cd "src" do
      system "go", "build", *std_go_args(ldflags:)
    end

    prefix.install "themes"
    pkgshare.install_symlink prefix/"themes"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oh-my-posh version")
    output = shell_output("#{bin}/oh-my-posh init bash")
    assert_match(%r{.cache/oh-my-posh/init\.\d+\.sh}, output)
  end
end
