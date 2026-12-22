class Cyme < Formula
  desc "List system USB buses and devices"
  homepage "https://github.com/tuna-f1sh/cyme"
  url "https://github.com/tuna-f1sh/cyme/archive/refs/tags/v3.1.0.tar.gz"
  sha256 "7056d9f38fcbf506e9a0c3159e17c5b2ac27f134d17791d159e14903a1e12afd"
  license "GPL-3.0-or-later"
  head "https://github.com/tuna-f1sh/cyme.git", branch: "main"

  bottle do
    manifest_sha256 "df02df890995b0617497d70f573d71e8780ed0388316e98a814adb65ff13c761"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "272107146a8596827dce64c8f99cbd24af317a3d7b61e57741b3e55c24fec429"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "da8c143865d24bbc0be2496d16551f6557c809798ec1742d1825f28644d24cb8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "97baadd96c4e7464c536b594c12ae7fc724a2d6c70374a906ae4c997eec92bb1"
    sha256 cellar: :any,                 arm64_linux:       "8dfa6518fbd68736907009620fb5278284369015542ab7f310e338cd5a7435c2"
    sha256 cellar: :any,                 x86_64_linux:      "8f24b6d7d10a6b56230a58501e8148cc4edaceb77451c7878f8aff25f252f672"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "umockdev" => :test

    # Mock USB devices using example from umockdev
    resource "homebrew-usbkbd.umockdev", :test do
      url "https://raw.githubusercontent.com/martinpitt/umockdev/1b58d24fb78e8297f2b0e96abb99fcbee7f37784/devices/input/usbkbd.umockdev"
      sha256 "cc7d5b277531630dbe7d93a74d24ff13f7740c5f96f6933b3ba8d1db54e25b7a"
    end
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    man1.install "doc/cyme.1"
    bash_completion.install "doc/cyme.bash" => "cyme"
    zsh_completion.install "doc/_cyme"
    fish_completion.install "doc/cyme.fish"
  end

  test do
    output = JSON.parse(shell_output("#{bin}/cyme --tree --json"))
    assert_includes output, "buses"

    if OS.linux?
      resource("homebrew-usbkbd.umockdev").stage(testpath)

      umockdev_run = "#{formula_opt_bin("umockdev")}/umockdev-run --device usbkbd.umockdev"
      assert_equal <<~EOS, shell_output("#{umockdev_run} -- #{bin}/cyme --no-padding --tree")
        ● 1-0 EHCI Host Controller Linux 3.10.0-2-generic ehci_hcd -
        └──⊛    1   2 0x8087 0x0020 Integrated Rate Matching Hub - usb
           └──⊛    5   4 0x17ef 0x1005 ThinkPad X200 Ultrabase (42X4963 ) - usb
              └──⊛    4   7 0x05f3 0x0081 Kinesis Keyboard Hub - usb
                 └──○    2   9 0x05f3 0x0007 Kinesis Advantage PRO MPC/USB Keyboard - usb
      EOS
    else
      assert_predicate output["buses"], :present?
    end
  end
end
