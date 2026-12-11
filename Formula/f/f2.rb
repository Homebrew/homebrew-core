class F2 < Formula
  desc "Command-line batch renaming tool"
  homepage "https://f2.freshman.tech"
  url "https://github.com/ayoisaiah/f2/archive/refs/tags/v2.3.0.tar.gz"
  sha256 "79694be555070d1403ef6c935370baca4ec0dfa0ab1ce8c48a9922a72d3b3f18"
  license "MIT"
  head "https://github.com/ayoisaiah/f2.git", branch: "master"

  # Upstream may add/remove tags before releasing a version, so we check
  # GitHub releases instead of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "46253d5cbe017e6144898440498ba5d951b8c1988072fe1325c440252fd192e7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "44bd5acc78d8271c628ca6fde312c0b472ef1354810548cc8a18b0beef673454"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "44bd5acc78d8271c628ca6fde312c0b472ef1354810548cc8a18b0beef673454"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "44bd5acc78d8271c628ca6fde312c0b472ef1354810548cc8a18b0beef673454"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f15f95bdd58445d2ee19ed05261a1bdd4fde4cb91931e4eb9fbf0960a3bd6177"
    sha256 cellar: :any,                 x86_64_linux:      "eef4e6312a707b5053f89545757faa6d8c1550b28a0b459a625e79d75a9da953"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/f2"

    bash_completion.install "scripts/completions/f2.bash" => "f2"
    fish_completion.install "scripts/completions/f2.fish"
    zsh_completion.install "scripts/completions/f2.zsh" => "_f2"
  end

  test do
    touch "test1-foo.foo"
    touch "test2-foo.foo"
    system bin/"f2", "-s", "-f", ".foo", "-r", ".bar", "-x"
    assert_path_exists testpath/"test1-foo.bar"
    assert_path_exists testpath/"test2-foo.bar"
    refute_path_exists testpath/"test1-foo.foo"
    refute_path_exists testpath/"test2-foo.foo"
  end
end
