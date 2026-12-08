class Zuban < Formula
  desc "Python language server and type checker, written in Rust"
  homepage "https://zubanls.com/"
  url "https://github.com/zubanls/zuban/archive/refs/tags/v0.11.2.tar.gz"
  sha256 "6e4a95cdb22d1653cffc6f9ae38f287edfc190f2cc9a0f994539efb17b1b0ced"
  license "AGPL-3.0-only"
  head "https://github.com/zubanls/zuban.git", branch: "master"

  bottle do
    manifest_sha256 "a060fd51cbc7220dcbe1712b7a0f5cecd79f2733b6184184f8189ab9e6980dbd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "53ae9a8f59875ceef3aadc0de7a6548e0600f5521fd0462d1eaeb0abd58b9f83"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9cc3640fb2cbfba8e7f36d166fdca020e641331d828d070398094692eb1621c0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0a6671e5dcde17f6a3c1446c91f6f2cf7a589783ab5f682977d833732e66b064"
    sha256 cellar: :any,                 arm64_linux:       "fcee924de1f243f785988d622e3cf66b26dec7c59c351f746b31e763c9b9b40c"
    sha256 cellar: :any,                 x86_64_linux:      "3e994cccc9a428d9d61a7a58a07a1e147ef13fc5129089ad69c0e345925dc459"
  end

  depends_on "rust" => :build

  resource "typeshed" do
    url "https://github.com/python/typeshed/archive/bfb82380a8688a981897d923a90f5d210623081c.tar.gz"
    version "bfb82380a8688a981897d923a90f5d210623081c"
    sha256 "d2c8796875fdd6dc16f8d0afa043ca602340a99ec159878d0c455433bac20ecf"

    livecheck do
      url "https://api.github.com/repos/zubanls/zuban/contents/third_party/typeshed?ref=v#{LATEST_VERSION}"
      strategy :json do |json|
        json["sha"]
      end
    end
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    (buildpath/"third_party/typeshed").install resource("typeshed")

    system "cargo", "install", *std_cargo_args(path: "crates/zuban")
    libexec.install (buildpath/"third_party/typeshed").children
    bin.env_script_all_files libexec/"bin", ZUBAN_TYPESHED: libexec
  end

  test do
    %w[zmypy zuban].each do |cmd|
      assert_match version.to_s, shell_output("#{bin}/#{cmd} --version")
    end

    (testpath/"t.py").write <<~PY
      def f(x: int) -> int:
        return "nope"
    PY
    out = shell_output("#{bin}/zuban check #{testpath}/t.py 2>&1", 1)
    assert_match "Incompatible return value type", out
  end
end
