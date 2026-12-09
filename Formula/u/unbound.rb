class Unbound < Formula
  desc "Validating, recursive, caching DNS resolver"
  homepage "https://www.unbound.net"
  url "https://nlnetlabs.nl/downloads/unbound/unbound-1.26.3.tar.gz"
  sha256 "9a5d920d9bfbfda561a9e14fad286f3d76906d037c5a152c75c895539da5df04"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/NLnetLabs/unbound.git", branch: "master"

  # We check the GitHub repo tags instead of
  # https://nlnetlabs.nl/downloads/unbound/ since the first-party site has a
  # tendency to lead to an `execution expired` error.
  livecheck do
    url :head
    regex(/^(?:release-)?v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "fdff741fc36b1e85480110ef2f4a95bdab1226d2a3b3987523bc80ab8bd34747"
    sha256 arm64_golden_gate: "ed673ebdb3de870834b3c4bc822169e33e99f52ea0d2749423d262dffde771d1"
    sha256 arm64_tahoe:       "7d17044a640ec80cc5c7edd6dbd9d7f61e5dc9a522599d6784cb16a329f14f6f"
    sha256 arm64_sequoia:     "f75ca4004203ced3f71be48cb6966818d54b27f3003a2a31fdbba3b180c49a1b"
    sha256 arm64_linux:       "05161b3f9984b4c9136dc62dffbdb050912d4b730655c57ebf89162a9d093ad0"
    sha256 x86_64_linux:      "7ed2df9c17f5385c5db842096e0c8a995b04857e3d7cbf8047f17264b37ef99a"
  end

  depends_on "libevent"
  depends_on "libnghttp2"
  depends_on "openssl@4"

  uses_from_macos "expat"

  deny_network_access!

  def install
    expat_prefix = if OS.mac?
      sdk_path = MacOS.sdk_for_formula(self).path
      "#{sdk_path}/usr"
    else
      formula_opt_prefix("expat")
    end
    openssl_prefix = dep("openssl").opt_prefix
    args = %W[
      --prefix=#{prefix}
      --sysconfdir=#{etc}
      --enable-event-api
      --enable-tfo-client
      --enable-tfo-server
      --with-libevent=#{formula_opt_prefix("libevent")}
      --with-libexpat=#{expat_prefix}
      --with-libnghttp2=#{formula_opt_prefix("libnghttp2")}
      --with-ssl=#{openssl_prefix}
    ]

    system "./configure", *args

    inreplace "doc/example.conf", 'username: "unbound"', 'username: "@@HOMEBREW-UNBOUND-USER@@"'
    system "make"
    system "make", "install"
  end

  post_install_steps do
    if_path_exists "{{etc}}/unbound/unbound.conf" do
      inreplace "unbound/unbound.conf", 'username: "@@HOMEBREW-UNBOUND-USER@@"', 'username: "{{user}}"',
                base: :etc, audit_result: false
    end
  end

  service do
    run [opt_sbin/"unbound", "-d", "-c", etc/"unbound/unbound.conf"]
    keep_alive true
    require_root true
  end

  test do
    system sbin/"unbound-control-setup", "-d", testpath
  end
end
