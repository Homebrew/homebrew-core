class Derby < Formula
  desc "Apache Derby is an embedded relational database running on JVM"
  homepage "https://db.apache.org/derby/"
  url "https://www.apache.org/dyn/closer.lua?path=db/derby/db-derby-10.17.1.0/db-derby-10.17.1.0-bin.tar.gz"
  mirror "https://archive.apache.org/dist/db/derby/db-derby-10.17.1.0/db-derby-10.17.1.0-bin.tar.gz"
  sha256 "cbcfe4a0f07aab943cf89978f38d9047a9783233a770c54074bf555a65bedd42"
  license "Apache-2.0"

  bottle do
    rebuild 3
    manifest_sha256 "0ce3e16d0413fc251380083ee05e570414693b74e951fd3ced9499051639aecc"
    sha256 cellar: :any_skip_relocation, all: "e7ed627ed2f1ea6529efac7f4b480874f4903e5ff671b1f9b885d470132231ab"
  end

  # Project is retired and will have no further releases
  # See https://db.apache.org/derby/#Derby+Retired
  deprecate! date: "2026-01-03", because: :unsupported
  disable! date: "2027-01-03", because: :unsupported

  depends_on "openjdk"

  allow_network_access! :test

  def install
    env = Language::Java.java_home_env.merge(DERBY_INSTALL: libexec, DERBY_HOME: libexec)
    rm_r(Dir["bin/*.bat"])
    libexec.install %w[lib test index.html LICENSE NOTICE RELEASE-NOTES.html
                       KEYS docs javadoc demo]
    bin.install Dir["bin/*"]
    bin.env_script_all_files libexec/"bin", env
  end

  service do
    run [opt_bin/"NetworkServerControl", "-h", "127.0.0.1", "start"]
    keep_alive true
    working_dir var/"derby"
  end

  test do
    assert_match "libexec/lib/derby.jar] #{version}", shell_output(bin/"sysinfo")

    pid = spawn bin/"startNetworkServer"
    begin
      sleep 12
      system bin/"stopNetworkServer"
    ensure
      Process.wait(pid)
    end
  end
end
