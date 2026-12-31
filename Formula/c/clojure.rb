class Clojure < Formula
  desc "Dynamic, general-purpose programming language"
  homepage "https://clojure.org"
  url "https://github.com/clojure/brew-install/releases/download/1.12.8.1698/clojure-tools-1.12.8.1698.tar.gz"
  mirror "https://download.clojure.org/install/clojure-tools-1.12.8.1698.tar.gz"
  sha256 "b308485e4883ef6b0fdaf3672c5e4232bdefabca8a39acb4ebeccaa4d20ead6b"
  license "EPL-1.0"
  version_scheme 1
  compatibility_version 1

  livecheck do
    url "https://raw.githubusercontent.com/clojure/homebrew-tools/master/Formula/clojure.rb"
    regex(/url ".*?clojure-tools-v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "9ca327254070e21d70ff39b5d23e7c66b6cacc8329747d76cf8b34ce9846c0f7"
    sha256 cellar: :any_skip_relocation, all: "bd8f871e9e621cb4a5fa0c4c21e212e4b06f0798d109c38a57a93502689ef7ac"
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
