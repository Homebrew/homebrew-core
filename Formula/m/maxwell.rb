class Maxwell < Formula
  desc "Reads MySQL binlogs and writes row updates as JSON to Kafka"
  homepage "https://maxwells-daemon.io/"
  url "https://github.com/zendesk/maxwell/releases/download/v1.48.0/maxwell-1.48.0.tar.gz"
  sha256 "89904f60d1a2cb3d173c8a8957cf757fec9c18783efc9524a31a43168fc70162"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a52c5833ae0661cd8e7471e4eacf94b16781d6198c8b0ca6167acdb0cf0e281a"
    sha256 cellar: :any_skip_relocation, all: "dbb9fdd48e6e0e31ec2070771957aa18eca7f652593a6f542fda52ce4094bbe0"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install Dir["*"]

    %w[maxwell maxwell-bootstrap].each do |f|
      bin.install libexec/"bin/#{f}"
    end

    bin.env_script_all_files(libexec/"bin", Language::Java.java_home_env)
  end

  test do
    log = testpath/"maxwell.log"

    # Tell Maxwell to connect to a bogus host name so we don't actually connect to a local instance
    # The '.invalid' TLD is reserved as never to be installed as a valid TLD.
    with_test_process(bin/"maxwell", "--host", "not.real.invalid", [:out, :err] => log.to_s) do
      sleep 15

      # Validate that we actually got in to Maxwell far enough to attempt to connect.
      assert_match "CommunicationsException: Communications link failure", log.read
    end
  end
end
