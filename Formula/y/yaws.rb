class Yaws < Formula
  desc "Webserver for dynamic content (written in Erlang)"
  homepage "https://erlyaws.github.io/"
  url "https://github.com/erlyaws/yaws/archive/refs/tags/yaws-2.4.1.tar.gz"
  sha256 "ba93c556fd78e7b02c6f52c6a6a547ad169d252c2cdcc89e7688aad101e1f5d1"
  license "BSD-3-Clause"
  head "https://github.com/erlyaws/yaws.git", branch: "master"

  livecheck do
    url :stable
    regex(/yaws[._-]v?(\d+(?:\.\d+)+)/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a81ee6943d62f0515aedb7c32d15bbbeeefb060610c6235ccbf7be2ca6f92937"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a0bfab8e216076c95bdb7bff862a6a6725787c20479c80f384af8ce48b44834e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "81e904f451f7e334142f247106cb7118d358656de5f324bbbbdcb8ba09addcd4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0b0b665d51ac517b4baafb0bc6f43442aee5871025d72804cea47cde6cb343f4"
    sha256 cellar: :any,                 arm64_linux:       "38011e7a689ed20c24a0fdfde173b80aa6626033b42f0627db7669eb59ce3690"
    sha256 cellar: :any,                 x86_64_linux:      "ace02bdcd253cb210e3e2048c0088305979abdca2fbd8858da180d2465235c71"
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
