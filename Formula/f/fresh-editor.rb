class FreshEditor < Formula
  desc "Text editor for your terminal: easy, powerful and fast"
  homepage "https://sinelaw.github.io/fresh/"
  url "https://github.com/sinelaw/fresh/archive/refs/tags/v0.5.11.tar.gz"
  sha256 "b4cdf4fa892cff195991c53c80a04ee22f1b705959a9cbcbee6ea21446d7b173"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "1c476d2f7760920dd824408bc02fc96f4f41858f56daf72e94a49db82cc6c402"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3acc91b64564fc80f2913aa8b5312016d2771bb3f52bbdb7b6b0413069ad6fe4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fe107a706ae23a406637d388b08fccbc4b69081a832028a91439f9aa5afee658"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cb2f3887255d5d451a268c3ff91b025376d8ef0f9f7ba78e31ecbc3789bdb523"
    sha256 cellar: :any,                 arm64_linux:       "bdfe6f66b0f71d4d5344e061e6224a4b5073f61eacd5d8f37a08313e3fbd6e0b"
    sha256 cellar: :any,                 x86_64_linux:      "69e8961a09f0b6668a8dab1346b7b0af3439715e5db7c8267941f345c48d31b8"
  end

  depends_on "rust" => :build

  uses_from_macos "llvm" => :build # for libclang to build rquickjs-sys

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/fresh-editor")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fresh --version")
    assert_equal "high-contrast", JSON.parse(shell_output("#{bin}/fresh --dump-config"))["theme"]
  end
end
