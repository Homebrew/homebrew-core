class Ucloud < Formula
  desc "Official tool for managing UCloud services"
  homepage "https://www.ucloud.cn"
  url "https://github.com/ucloud/ucloud-cli/archive/refs/tags/v0.3.12.tar.gz"
  sha256 "ea9c7f9d21a31e553b27e3846a1bff48a8ba93bf1c036ffecec7900977a5f2c4"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "d18bc833e2059689c783b1fa5d619bd0fefc66d3995d2053ae4951f83a0f5ca0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bc0ef11cfc19b9851a3b8fee2b45aa665c66e0fba8403538e1c1b96ba1a9b682"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bc0ef11cfc19b9851a3b8fee2b45aa665c66e0fba8403538e1c1b96ba1a9b682"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bc0ef11cfc19b9851a3b8fee2b45aa665c66e0fba8403538e1c1b96ba1a9b682"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "52c79eaeb796febb1d18d8e578bb7edb6c1996c4f626b85378b991dbafd8466d"
    sha256 cellar: :any,                 x86_64_linux:      "70226e7597af0cdaccec1059428fdc0795eb1f1f1e3475d1fb683132144ea8dd"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/ucloud/ucloud-cli/cmd/internal/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    system bin/"ucloud", "config", "--project-id", "org-test", "--profile", "default", "--active", "true"
    config_json = (testpath/".ucloud/config.json").read
    assert_match '"project_id":"org-test"', config_json
    assert_match version.to_s, shell_output("#{bin}/ucloud --version")
  end
end
