class OhMyPosh < Formula
  desc "Prompt theme engine for any shell"
  homepage "https://ohmyposh.dev"
  url "https://github.com/JanDeDobbeleer/oh-my-posh/archive/refs/tags/v33.5.1.tar.gz"
  sha256 "9b87bb3012a770d4ee2248d33cc9407b8851e15a85121e3d269be5c7ace87aa8"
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
    manifest_sha256 "02ef1def8b127fb7fe594ed78c0f00da5bcf6cf0e0e88e73d1b8feb8279d4006"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a16be144f83319fa91e7a28d51150d1396d8765842207550f67302c981116276"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b2c2f36c1f08efaac2fbb2b49d03d51fc07996f439b0ed72108ce15068678541"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "228644fc903a0ef47344d148199be442fbbac6f437f4971065c5d9c750763a1c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "db81733a9da518ff7e2cf28b7f45c4939094e4c1118df7436ba9707af665aecc"
    sha256 cellar: :any,                 x86_64_linux:      "30b010ff9eff0a76bac0a76f10332ba2c1b73ec0f48569d3d176d800abc7aa43"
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
