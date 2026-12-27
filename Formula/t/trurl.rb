class Trurl < Formula
  desc "Command-line tool for URL parsing and manipulation"
  homepage "https://curl.se/trurl/"
  url "https://github.com/curl/trurl/releases/download/trurl-0.16.2/trurl-0.16.2.tar.gz"
  sha256 "b07ef059eb1655a88bf964046a6c7205613b04492c510c8ec87528e2d12d616f"
  license "curl"
  head "https://github.com/curl/trurl.git", branch: "master"

  bottle do
    manifest_sha256 "d6b6d6130bf660439c725ea577eda15883cf924178f6f4e5ad7d416bbe70ffaf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "edd03c082255f7c22435ff3a15b52d3e529167dbede0d007f5eb258b0a08c97f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "03d6d74bd87d271ddd75bbcab460fae7f4d8b7b39c1743a511c306708271f555"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2f08d81600b91c0075f8173a1e5ac8649b5e15148cd103bc43f4ff5c2f876b49"
    sha256 cellar: :any,                 arm64_linux:       "1d173c3ac7c270a705d6548d75b962a2ed94f264461392dd064f36db511430d5"
    sha256 cellar: :any,                 x86_64_linux:      "1354babf2046edd85062b582e91022334ff1198f1b7866900995f9b982884126"
  end

  uses_from_macos "curl", since: :ventura # uses CURLUE_NO_ZONEID, available since curl 7.81.0

  deny_network_access!

  def install
    system "make"
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    output = shell_output("#{bin}/trurl https://example.com/hello.html " \
                          "--default-port --get '{scheme} {port} {path}'").chomp
    assert_equal "https 443 /hello.html", output
  end
end
