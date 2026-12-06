class Webfs < Formula
  desc "HTTP server for purely static content"
  homepage "https://web.archive.org/web/20261112093213/https://linux.bytesex.org/misc/webfs.html"
  url "https://web.archive.org/web/20261112093213/https://www.kraxel.org/releases/webfs/webfs-1.21.tar.gz"
  mirror "https://distfiles.macports.org/webfs/webfs-1.21.tar.gz"
  sha256 "98c1cb93473df08e166e848e549f86402e94a2f727366925b1c54ab31064a62a"
  license "GPL-2.0-or-later"
  revision 2

  bottle do
    manifest_sha256 "541445e4dcca10487466eeb134a27e6d71ca963d54f756365139ef2b0d678867"
    sha256               arm64_golden_gate: "0748d6becb3db7598c4d1ba478f9ccf2c6dac0ef4b386e8f51f563deebd6459f"
    sha256               arm64_tahoe:       "f9f5bab18e9e95db07eac63bc5912da746d6c65079ad9f369c02707eac6231ae"
    sha256               arm64_sequoia:     "028458cad840c4a8702c7cef628be8ab33c46d7fa5cbdb9695990b0ac581b8ed"
    sha256               arm64_sonoma:      "eca50edb019731ee1e2757b9c43e8b5fd31f50338c1417a95cf96f347940276d"
    sha256 cellar: :any, sonoma:            "99831a510f30a665d3becf15679fcbc4cfd84c68ea5439b9c8d8b4f5302c658a"
    sha256               arm64_linux:       "37889030ee60e415cf3280fa50faabf88481ce0b2fc1eb6b090ba10cde3512e2"
    sha256               x86_64_linux:      "b92029c45a57cfd2461a4ebab150aef802b581d4a95971df5c122a2369c8359c"
  end

  deprecate! date: "2026-12-06", because: :unmaintained
  disable! date: "2027-06-06", because: :unmaintained

  depends_on "httpd" => :build
  depends_on "openssl@4"

  patch :p0 do
    file "Patches/webfs/patch-ls.c"
    type :unofficial
  end

  allow_network_access! :test

  def install
    ENV["prefix"]=prefix
    args = ["mimefile=#{etc}/httpd/mime.types"]
    args << "SHELL=bash" unless OS.mac?
    system "make", "install", *args
  end

  test do
    port = free_port
    with_test_process(bin/"webfsd", "-F", "-p", port.to_s, signal: "INT") do
      sleep 5
      assert_match %r{webfs/1.21}, shell_output("curl localhost:#{port}")
    end
  end
end
