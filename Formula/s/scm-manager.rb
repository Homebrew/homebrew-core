class ScmManager < Formula
  desc "Manage Git, Mercurial, and Subversion repos over HTTP"
  homepage "https://www.scm-manager.org"
  url "https://packages.scm-manager.org/repository/releases/sonia/scm/packaging/unix/3.12.4/unix-3.12.4.tar.gz"
  sha256 "e08f81c652b2a522061f78eedce6131f1dd1f341bf02248afbaa00406ae6afc6"
  license all_of: ["Apache-2.0", "MIT"]

  livecheck do
    url "https://scm-manager.org/download/"
    regex(/href=.*?unix[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "f7bc03cd6c656ed25ea6dac5e59f55900c23b2cda385fa7bcea6114f4ca877c2"
    sha256 cellar: :any_skip_relocation, all: "bc5a253e87780aca06d06e0a34af0ed09401cdbca6c7622ad792799b4331038e"
  end

  depends_on "jsvc"
  depends_on "openjdk"

  allow_network_access! :test

  def install
    # Replace pre-built `jsvc` with formula to add Apple Silicon support
    inreplace "bin/scm-server", %r{ \$BASEDIR/libexec/jsvc-.*"}, " #{formula_opt_bin("jsvc")}/jsvc\""
    rm Dir["libexec/jsvc-*"]
    libexec.install Dir["*"]

    env = Language::Java.overridable_java_home_env
    env["BASEDIR"] = libexec
    env["REPO"] = libexec/"lib"
    (bin/"scm-server").write_env_script libexec/"bin/scm-server", env
  end

  service do
    run [opt_bin/"scm-server"]
  end

  test do
    port = free_port

    cp libexec/"conf/config.yml", testpath
    inreplace testpath/"config.yml" do |s|
      s.gsub! "./work", testpath/"work"
      s.gsub! "port: 8080", "port: #{port}"
    end
    ENV["JETTY_BASE"] = testpath
    pid = spawn bin/"scm-server"
    output = shell_output("curl --silent --retry 5 --retry-connrefused http://localhost:#{port}/scm/")
    assert_match "<title>SCM-Manager</title>", output
  ensure
    Process.kill "TERM", pid
    Process.wait pid
  end
end
