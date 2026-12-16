class SolrAT811 < Formula
  desc "Enterprise search platform from the Apache Lucene project"
  homepage "https://solr.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=lucene/solr/8.11.4/solr-8.11.4.tgz"
  mirror "https://archive.apache.org/dist/lucene/solr/8.11.4/solr-8.11.4.tgz"
  sha256 "163fbdf246bbd78910bc36c3257ad50cdf31ccc3329a5ef885c23c9ef69e0ebe"
  license "Apache-2.0"

  bottle do
    rebuild 1
    manifest_sha256 "6cd3f623a9280960f8a3d10c11b6edb08709db01e335dd295ceea2b8c256257e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ae60b64f557fc5afdc67cfc57cb5763e3d0411e609ae7b245d2eaaec1c72310"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5ce03d79a34e4a9ff3503505b1181905a4fe2296f09413b1fd785adb4f8241bc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5ce03d79a34e4a9ff3503505b1181905a4fe2296f09413b1fd785adb4f8241bc"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "5ce03d79a34e4a9ff3503505b1181905a4fe2296f09413b1fd785adb4f8241bc"
    sha256 cellar: :any_skip_relocation, sonoma:            "3002d0e561a683b264425cfee6a6111f8615eeb590c7d3bbd0c591e976e01868"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5ce03d79a34e4a9ff3503505b1181905a4fe2296f09413b1fd785adb4f8241bc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5ce03d79a34e4a9ff3503505b1181905a4fe2296f09413b1fd785adb4f8241bc"
  end

  keg_only :versioned_formula

  # Solr 8 reached end of life (EOL) on 2024-10-25:
  # https://solr.apache.org/news.html#solr-8-reaches-end-of-life
  deprecate! date: "2025-11-07", because: :unsupported
  disable! date: "2026-11-07", because: :unsupported

  depends_on "openjdk"

  allow_network_access! [:build, :test]

  def install
    pkgshare.install "bin/solr.in.sh"
    (var/"lib/solr").install "server/solr/README.txt", "server/solr/solr.xml", "server/solr/zoo.cfg"
    prefix.install "contrib", "dist", "licenses", "server"
    bin.install "bin/solr", "bin/post", "bin/oom_solr.sh"

    env = Language::Java.overridable_java_home_env
    env["SOLR_HOME"] = "${SOLR_HOME:-#{var}/lib/solr}"
    env["SOLR_LOGS_DIR"] = "${SOLR_LOGS_DIR:-#{var}/log/solr}"
    env["SOLR_PID_DIR"] = "${SOLR_PID_DIR:-#{var}/run/solr}"
    bin.env_script_all_files libexec, env

    inreplace libexec/"solr", "/usr/local/share/solr", pkgshare
  end

  post_install_steps do
    mkdir_p "run/solr", base: :var
    mkdir_p "log/solr", base: :var
  end

  service do
    run [opt_bin/"solr", "start", "-f", "-s", HOMEBREW_PREFIX/"var/lib/solr"]
    working_dir HOMEBREW_PREFIX
  end

  test do
    # Test fails in docker, see https://github.com/apache/solr/pull/250
    # Newset solr version has been fixed, this legacy version will not be patched,
    # so just ignore the test.
    return if OS.linux? && ENV["HOMEBREW_GITHUB_ACTIONS"]

    ENV["SOLR_PID_DIR"] = testpath

    # Info detects no Solr node => exit code 3
    assert_match "No Solr nodes are running", shell_output("#{bin}/solr status", 3)
  end
end
