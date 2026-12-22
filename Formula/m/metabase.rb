class Metabase < Formula
  desc "Business intelligence report server"
  homepage "https://www.metabase.com/"
  url "https://downloads.metabase.com/v0.66.3/metabase.jar"
  sha256 "30a89693b06e9eccda8e2695027de03bcf4cdb3b75344b9b81ed15c4052c8bae"
  license "AGPL-3.0-only"

  # The first-party download page only provides an unversioned link to the
  # latest OSS jar file. We check the "latest" GitHub release, as the release
  # body text contains a versioned link to the OSS jar file.
  livecheck do
    url "https://github.com/metabase/metabase.git"
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "5e9fc6045d783af48e337abdd13337bcc6a8c2c2ebb9657a295c8972ee415b8c"
    sha256 cellar: :any_skip_relocation, all: "2b9eaf031d95a04589e321393a2a51e5968b61aa538473253b1bde983e2f053a"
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
