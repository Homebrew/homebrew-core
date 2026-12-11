class Yaws < Formula
  desc "Webserver for dynamic content (written in Erlang)"
  homepage "https://erlyaws.github.io/"
  url "https://github.com/erlyaws/yaws/archive/refs/tags/yaws-2.4.0.tar.gz"
  sha256 "d83c0554956393425ebcdbb70134badf1e13cc1adcb5d9e9c7064427812270fc"
  license "BSD-3-Clause"
  head "https://github.com/erlyaws/yaws.git", branch: "master"

  livecheck do
    url :stable
    regex(/yaws[._-]v?(\d+(?:\.\d+)+)/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a7ab0ec0b04d909a4e8d93cef5319d6873928196f2573568f3e034f19b5661d0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e287c227fd920e14e8e4b627310a988bfad4e45c2ea37e2c74f15c99588c063a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6eb791803a2a990fa15400e1b84f9dd98b683b7221a6ab7d9e0b5321538a206e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ae19aa55026f7efe0bc074bbbdf2147aded4a3e5ebd62f5ca7f37f6f0d2a87d0"
    sha256 cellar: :any,                 arm64_linux:       "db7ee6f397e172b06d2eb0198501df8e2fc6875b2cff0f02cc1dcc8861c03219"
    sha256 cellar: :any,                 x86_64_linux:      "b946c79bda43f0943d0440a70f336de630e10a76be0d62ef8b41ce1cc5f5feb1"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "erlang"

  on_linux do
    depends_on "linux-pam"
  end

  # the default config expects these folders to exist
  skip_clean "var/log/yaws"
  skip_clean "lib/yaws/examples/ebin"
  skip_clean "lib/yaws/examples/include"

  allow_network_access! :test

  def install
    # Ensure pam headers are found on Xcode-only installs
    pam_include = OS.mac? ? "#{MacOS.sdk_path}/usr/include" : formula_opt_include("linux-pam")
    args = %W[--with-extrainclude=#{pam_include}/security]

    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", *args, *std_configure_args
    system "make", "install", "WARNINGS_AS_ERRORS="
    system "make", "-C", "applications/yapp", "install"

    # the default config expects these folders to exist
    (lib/"yaws/examples/ebin").mkpath
    (lib/"yaws/examples/include").mkpath

    # Remove Homebrew shims references on Linux
    inreplace prefix.glob("var/yaws/www/*/Makefile"), Superenv.shims_path, "/usr/bin" if OS.linux?

    (var/"log/yaws").mkpath
    (var/"yaws/www").mkpath
  end

  test do
    user = "user"
    password = "password"
    port = free_port

    (testpath/"www/example.txt").write <<~EOS
      Hello World!
    EOS

    log_dir = mkdir(testpath/"log").first
    ebin_dir = mkdir(testpath/"ebin").first
    include_dir = mkdir(testpath/"include").first
    (testpath/"yaws.conf").write <<~EOS
      logdir = #{log_dir}
      ebin_dir = #{ebin_dir}
      include_dir = #{include_dir}

      <server localhost>
        port = #{port}
        listen = 127.0.0.1
        docroot = #{testpath}/www
        <auth>
                realm = foobar
                dir = /
                user = #{user}:#{password}
        </auth>
      </server>
    EOS
    spawn bin/"yaws", "-c", testpath/"yaws.conf", "--erlarg", "-noshell"
    sleep 6

    output = shell_output("curl --silent localhost:#{port}/example.txt")
    assert_match "401 authentication needed", output

    output = shell_output("curl --user #{user}:#{password} --silent localhost:#{port}/example.txt")
    assert_equal "Hello World!\n", output
  end
end
