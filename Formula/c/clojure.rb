class Clojure < Formula
  desc "Dynamic, general-purpose programming language"
  homepage "https://clojure.org"
  url "https://github.com/clojure/brew-install/releases/download/1.12.8.1686/clojure-tools-1.12.8.1686.tar.gz"
  mirror "https://download.clojure.org/install/clojure-tools-1.12.8.1686.tar.gz"
  sha256 "0615476c9e4f36212169653b7023a9a9703133c32c98d386b187bfb0c8f8d059"
  license "EPL-1.0"
  version_scheme 1
  compatibility_version 1

  livecheck do
    url "https://raw.githubusercontent.com/clojure/homebrew-tools/master/Formula/clojure.rb"
    regex(/url ".*?clojure-tools-v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "e7ff0c81cfc67f90250b000abf8c6013de6a914afa1f554612a35387e072999e"
    sha256 cellar: :any_skip_relocation, all: "a2dcd1d0222f167ab350bf8d64fe16465c3df95044852e0ebb9e327660897a7e"
  end

  depends_on "openjdk"
  depends_on "rlwrap"

  uses_from_macos "ruby" => :build

  allow_network_access! :test

  def install
    system "./install.sh", prefix
    bin.env_script_all_files libexec/"bin", Language::Java.overridable_java_home_env
  end

  test do
    ENV["TERM"] = "xterm"
    assert_equal "2", shell_output("#{bin}/clojure -e \"(+ 1 1)\"").strip

    require "io/console"
    require "pty"
    # `clj` wraps clojure with rlwrap, which needs a sized tty
    PTY.spawn("#{bin}/clj -e '(* 6 7)' > out") do |r, _w, pid|
      r.winsize = [24, 80]
      r.read
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    ensure
      Process.wait(pid)
    end
    assert_match "42", (testpath/"out").read
  end
end
