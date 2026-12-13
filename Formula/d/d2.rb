class D2 < Formula
  desc "Modern diagram scripting language that turns text to diagrams"
  homepage "https://d2lang.com/"
  url "https://github.com/d2lang/d2/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "493a8f18459c92897c23c814563e3228d327eb62b2b1f47b42064c26ef6fabf3"
  license "MPL-2.0"
  head "https://github.com/d2lang/d2.git", branch: "master"

  bottle do
    manifest_sha256 "bd38a3e974c713ef423e38ea0d5878986f4fcc962de892b419f160178f85f110"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7df8d3a4e0488f6a67b85b53984efc0f85169f60df4ca4ff128a53a357568ae4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7df8d3a4e0488f6a67b85b53984efc0f85169f60df4ca4ff128a53a357568ae4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7df8d3a4e0488f6a67b85b53984efc0f85169f60df4ca4ff128a53a357568ae4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "965b9e91f9210f430fa70b6295fc46d751f10d48c3976144525a80877ad2936b"
    sha256 cellar: :any,                 x86_64_linux:      "8c0f638ea885d72a127ad8f2feabf63bde14604bc0de866d348dadea051605ae"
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
