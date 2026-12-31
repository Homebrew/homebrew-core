class Metabase < Formula
  desc "Business intelligence report server"
  homepage "https://www.metabase.com/"
  url "https://downloads.metabase.com/v0.66.4/metabase.jar"
  sha256 "f986df56e6c96f7eee732cf0a874ad9179f40f849de97f2260087312195989c5"
  license "AGPL-3.0-only"

  # The first-party download page only provides an unversioned link to the
  # latest OSS jar file. We check the "latest" GitHub release, as the release
  # body text contains a versioned link to the OSS jar file.
  livecheck do
    url "https://github.com/metabase/metabase.git"
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a220ac19787bf15d5db5953a9e567133ef29de4d1efc5a4c2821baf14f189899"
    sha256 cellar: :any_skip_relocation, all: "04871416614b3b57f424ca44c6a6476508d6f270196ae1f95c6b4cbbcd9ffc2b"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install "metabase.jar"
    bin.write_jar_script libexec/"metabase.jar", "metabase"
  end

  service do
    run opt_bin/"metabase"
    keep_alive true
    require_root true
    working_dir var/"metabase"
    log_path var/"metabase/server.log"
    error_log_path File::NULL
  end

  test do
    system bin/"metabase", "migrate", "up"
  end
end
