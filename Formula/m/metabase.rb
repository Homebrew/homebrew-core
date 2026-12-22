class Metabase < Formula
  desc "Business intelligence report server"
  homepage "https://www.metabase.com/"
  url "https://downloads.metabase.com/v0.66.1/metabase.jar"
  sha256 "3d33bba70c521c04cee8b3f8618e796eb60b60cd3e84d9e4d573c03c8f65cdee"
  license "AGPL-3.0-only"

  # The first-party download page only provides an unversioned link to the
  # latest OSS jar file. We check the "latest" GitHub release, as the release
  # body text contains a versioned link to the OSS jar file.
  livecheck do
    url "https://github.com/metabase/metabase.git"
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "310723cad7e30a17cc1d27bc9ad6983986ecd3fe656cd53def3e513473f12edc"
    sha256 cellar: :any_skip_relocation, all: "44d79510df2bc23baa5fe930c6db0758ede141a1da7ea9eab544d60e95ef6e14"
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
