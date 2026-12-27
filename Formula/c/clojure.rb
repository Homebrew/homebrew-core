class Clojure < Formula
  desc "Dynamic, general-purpose programming language"
  homepage "https://clojure.org"
  url "https://github.com/clojure/brew-install/releases/download/1.12.8.1691/clojure-tools-1.12.8.1691.tar.gz"
  mirror "https://download.clojure.org/install/clojure-tools-1.12.8.1691.tar.gz"
  sha256 "73ca623357c1c55f1859b6e57bda9470d54589e406a82cbea378f3b1605c6316"
  license "EPL-1.0"
  version_scheme 1
  compatibility_version 1

  livecheck do
    url "https://raw.githubusercontent.com/clojure/homebrew-tools/master/Formula/clojure.rb"
    regex(/url ".*?clojure-tools-v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "9f2b5938550ba4eff822a1cde18a9c52019b6be7d900878180d30ae534ee636b"
    sha256 cellar: :any_skip_relocation, all: "498dbe5b0e260f11dacbd7ef31ff9388bec345d15fc077dec16c387eb56c2a1d"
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
