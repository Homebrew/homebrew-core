class Ox < Formula
  desc "Independent Rust text editor that runs in your terminal"
  homepage "https://github.com/curlpipe/ox"
  url "https://github.com/curlpipe/ox/archive/refs/tags/0.8.0.tar.gz"
  sha256 "9bceb5c480b8768c268dc191bfa278b875815c1a6fcd3bc7c29a65becbbfb033"
  license "GPL-2.0-only"
  head "https://github.com/curlpipe/ox.git", branch: "master"

  bottle do
    manifest_sha256 "40f4d44d2e5647c941d4897be4cf39319d9b8518af8006aa0e416fabb745de80"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dff8ef5b87211d4e6348b63d774e3bb499e3628bb6b344569676fbcf773dcc0b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2bbb2706a5a88bc49a1035df8210e68a67c862741fc23b617b154a2f60706c95"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "41678b7c025a772829725dd68f35c70a0f8c4909db8978f4d0cbb938bf0e94da"
    sha256 cellar: :any,                 arm64_linux:       "e629a9ed0ad11a616a8b0518d871867221237f955808bf468f6393f3f6f63d7c"
    sha256 cellar: :any,                 x86_64_linux:      "84b37de4c91d7f1b2f0d7a60e4d8ba8a9e2b0b1464eed6636e36a70295a4e4fb"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # ox is a TUI application, hard to test in CI
    # see https://github.com/curlpipe/ox/issues/178 for discussions
    assert_match version.to_s, shell_output("#{bin}/ox --version")
  end
end
