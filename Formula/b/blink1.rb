class Blink1 < Formula
  desc "Control blink(1) indicator light"
  homepage "https://blink1.thingm.com/"
  url "https://github.com/todbot/blink1-tool.git",
      tag:      "v2.7.0",
      revision: "0562084594b55252f0b4ad9c1d47b7a6a04a98c4"
  license any_of: ["CC-BY-SA-4.0", "MIT"]
  head "https://github.com/todbot/blink1-tool.git", branch: "main"

  bottle do
    manifest_sha256 "eab6296db583b9b977fbad578942d579739941972f6d19d2b4a6e0eb6a1c1b78"
    sha256 cellar: :any, arm64_golden_gate: "abfa60e5a532636c8336eb963090f91fea13a55fcda3147e9a42449ab194a7fc"
    sha256 cellar: :any, arm64_tahoe:       "6fcf2dd7fc40e7e7d3c7b1e875e89edc0abeb7c2f3889cb93e45ce98ecfb18c6"
    sha256 cellar: :any, arm64_sequoia:     "8b5af4f2da13910881a1b6de6de216b343d74ea3dbec026dce5d7f30115c69e6"
    sha256 cellar: :any, arm64_linux:       "7a99cb947e2f9bc1339bfe10588ce5df6a7a189365b36b92bb0afa3b035c6903"
    sha256 cellar: :any, x86_64_linux:      "3c83b229d097ea9d07a0cffc429278401864185b9ff47e64106f8b27a5a5889d"
  end

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "systemd"
  end

  deny_network_access!

  def install
    mkdir_p [bin, include, lib/"pkgconfig"]
    system "make"
    system "make", "install", "install-dev", "PREFIX=#{prefix}"
  end

  test do
    system bin/"blink1-tool", "--version"
  end
end
