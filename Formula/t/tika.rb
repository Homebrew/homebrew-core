class Tika < Formula
  desc "Content analysis toolkit"
  homepage "https://tika.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=tika/4.3.0/tika-app-4.3.0.zip"
  mirror "https://archive.apache.org/dist/tika/4.3.0/tika-app-4.3.0.zip"
  sha256 "274a0766f9ffc98e28d7e5fa0f2e4f8165d24b8bbd71ef3e8145bdb5974e980b"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "c286947e197e7f057ea6215eb0c82295240dda2b4a779eb1ba40b502d338880f"
    sha256 cellar: :any_skip_relocation, all: "86ef539924245964b5f8f2043da6a6d9570b6bedcca0a662e541ff431270be8d"
  end

  depends_on "openjdk"

  resource "server" do
    url "https://www.apache.org/dyn/closer.lua?path=tika/4.3.0/tika-server-standard-4.3.0.zip"
    mirror "https://archive.apache.org/dist/tika/4.3.0/tika-server-standard-4.3.0.zip"
    sha256 "3a5b5599ff570ccb5cffd13a8d2bda15c4e8f6ca46f09f43dcd55fc2eda5c674"

    livecheck do
      formula :parent
    end
  end

  allow_network_access! :test

  def install
    odie "update `server` resource" if version != resource("server").version
    libexec.install "tika-app-#{version}.jar"
    bin.write_jar_script libexec/"tika-app-#{version}.jar", "tika"

    libexec.install resource("server")
    bin.write_jar_script libexec/"tika-server-standard-#{version}.jar", "tika-rest-server"
  end

  service do
    run [opt_bin/"tika-rest-server"]
    working_dir var/"tika"
  end

  test do
    pdf = test_fixtures("test.pdf")
    assert_equal "application/pdf\n", shell_output("#{bin}/tika --detect #{pdf}")

    port = free_port
    with_test_process(bin/"tika-rest-server", "--port=#{port}") do
      sleep 10
      response = shell_output("curl -s -i http://localhost:#{port}")
      assert_match "HTTP/1.1 200 OK", response
    end
  end
end
