class D2 < Formula
  desc "Modern diagram scripting language that turns text to diagrams"
  homepage "https://d2lang.com/"
  url "https://github.com/d2lang/d2/archive/refs/tags/v0.12.2.tar.gz"
  sha256 "fe53ade74d734b121811e3916209dfd77d9bf9091ca0ede9d7098692ccdd25be"
  license "MPL-2.0"
  head "https://github.com/d2lang/d2.git", branch: "master"

  bottle do
    manifest_sha256 "a44fb4d9d6f2ddff939da0d69c8ef804e3c1d3935ccbfa8bf71ba1af8730e711"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "94af50a05b6cb8282db822e1e595f10dfc6ca415d98ecae65546eebcce7792e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "94af50a05b6cb8282db822e1e595f10dfc6ca415d98ecae65546eebcce7792e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "94af50a05b6cb8282db822e1e595f10dfc6ca415d98ecae65546eebcce7792e0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fa49d7935d3a14cef69dba5b2b7a53a9f55167b302e0db0f4410f984cbfdbd3c"
    sha256 cellar: :any,                 x86_64_linux:      "1789ca0b9cf73ade624cee61642c2f4b248613ec37895bf0fe59128bc17dee9d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/d2lang/d2/lib/version.Version=v#{version}"
    system "go", "build", *std_go_args(ldflags:)
    man1.install "ci/release/template/man/d2.1"
  end

  test do
    test_file = testpath/"test.d2"
    test_file.write <<~EOS
      homebrew-core -> brew: depends
    EOS

    system bin/"d2", "test.d2"
    assert_path_exists testpath/"test.svg"

    assert_match "dagre is a directed graph layout algorithm implemented natively in Go by Dagro",
      shell_output("#{bin}/d2 layout dagre")

    assert_match version.to_s, shell_output("#{bin}/d2 version")
  end
end
