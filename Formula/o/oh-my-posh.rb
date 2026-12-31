class OhMyPosh < Formula
  desc "Prompt theme engine for any shell"
  homepage "https://ohmyposh.dev"
  url "https://github.com/JanDeDobbeleer/oh-my-posh/archive/refs/tags/v33.7.0.tar.gz"
  sha256 "138094eb756bbe33ab3440c3af360fb18140beb955fd95983cd9a8a5a33e4a23"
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
    manifest_sha256 "8126de9f1c0a072545e7c30a714f86bd966ce82590098cdbcd69a0f4f4685b19"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bee0a4e70b7ee6558d2cd1a624315d36388f3344c15c8f53ea57e7792e410924"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aec65fe5baaa999a5d83d89b1121e837b59c5f84e18309313d3f2f7ecbb3db1d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c2f7c232a308dd2c66892c254ec77c7d99c2eb061b38f9bd0e441f59a4e17d54"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9da52465b5d1090a2781dcbf7277f4890b0b92b7ae990124c7544af4c97c4340"
    sha256 cellar: :any,                 x86_64_linux:      "89d814ddc0156cf0aba9dc75b6d5ffcc0f04cb4eeb3a1f3d0f45bb2c6249d91f"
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
