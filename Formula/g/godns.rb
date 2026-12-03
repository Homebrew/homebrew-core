class Godns < Formula
  desc "Dynamic DNS client with multiple providers support"
  homepage "https://github.com/TimothyYe/godns"
  url "https://github.com/TimothyYe/godns/archive/refs/tags/v3.4.7.tar.gz"
  sha256 "8eee3dab5c894ac42aaf3797508c889f7d2f431778a58ceeb7b13cf41eafc1f3"
  license "Apache-2.0"
  head "https://github.com/TimothyYe/godns.git", branch: "master"

  bottle do
    manifest_sha256 "306b2ba6b20e0455ae4d57cb2f5aba1bdecc5f357ba28796139b7cba115cd97b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9bd2f3cc464a9b13ed3d180f2afaff2e52ee3aa8f814d35f714b03ffbd04e29b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9bd2f3cc464a9b13ed3d180f2afaff2e52ee3aa8f814d35f714b03ffbd04e29b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9bd2f3cc464a9b13ed3d180f2afaff2e52ee3aa8f814d35f714b03ffbd04e29b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0f454c4a029db52efb65a464e90eb29fea566f4e46efd19b37f7deb1e42063e9"
    sha256 cellar: :any,                 x86_64_linux:      "073a73bc76f555f42912cad98f20c54dea8bbdcf558150927eea0850bcd5b49a"
  end

  depends_on "go" => :build

  resource "web" do
    url "https://github.com/TimothyYe/godns/releases/download/v3.4.7/godns-web-v3.4.7.zip"
    sha256 "6f8363b33c8e41290262a592b57b0bc1505e4aee26fd579b70436d5cf5889390"

    livecheck do
      formula :parent
    end
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    resource("web").stage(buildpath/"internal/server/out")
    system "go", "build", *std_go_args(ldflags: "-X main.Version=v#{version}"), "./cmd/godns"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/godns -h")

    (testpath/"config.json").write "{}"
    output = shell_output("#{bin}/godns -c #{testpath}/config.json 2>&1", 1)
    assert_match "Invalid settings", output
  end
end
