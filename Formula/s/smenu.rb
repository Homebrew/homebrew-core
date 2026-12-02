class Smenu < Formula
  desc "Powerful and versatile CLI selection tool for interactive or scripting use"
  homepage "https://github.com/p-gen/smenu"
  url "https://github.com/p-gen/smenu/releases/download/v1.6.0/smenu-1.6.0.tar.bz2"
  sha256 "dd7affa67149b5ebb792764cf70ed982712b4008352aed3a43f7dad6b8bbe7dd"
  license "MPL-2.0"

  # Exclude release candidate tags
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "57dfd902af6feb871460e4acc09aad981ae7b7f6b8a4e69bc68178dfbad2752c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d9558f2bb6d765c4ec8661d62606c41118a4811def61a8337b491d973a2ab9cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "26050c0fa1f581ad189544cce44e5e7e2de81d060958968baf232c5659080d91"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "81410daf2356d0b83bdf8dc5e768f2e51555ca3f7706d2941a8336e228c27041"
    sha256 cellar: :any,                 arm64_linux:       "84171879fac33ccc3afaa67f552a048deb2a6b3a39e45758e0950e58d22d6273"
    sha256 cellar: :any,                 x86_64_linux:      "e1e2284eb6a5ef17cb957d0d7223cefdaac8da0ca6c22c2660cd5fd9f1c39863"
  end

  uses_from_macos "ncurses"

  deny_network_access!

  def install
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    require "pty"

    PTY.spawn(bin/"smenu", "--version") do |r, _w, _pid|
      r.winsize = [80, 60]

      begin
        assert_match version.to_s, r.read
      rescue Errno::EIO
        # GNU/Linux raises EIO when read is done on closed pty
      end
    end
  end
end
