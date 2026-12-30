class Ntfy < Formula
  desc "Send push notifications to your phone or desktop via PUT/POST"
  homepage "https://ntfy.sh/"
  url "https://github.com/binwiederhier/ntfy/archive/refs/tags/v2.41.0.tar.gz"
  sha256 "103d4ed7ae25581b334cc80ea78aa9ec743a1f3cfa7ac25b2a893e9ff7c3a64c"
  license any_of: ["Apache-2.0", "GPL-2.0-only"]
  head "https://github.com/binwiederhier/ntfy.git", branch: "main"

  bottle do
    manifest_sha256 "b9eeeb8bbb7c60c64a3adb3a0e73d05dc2338cb7809ee1556793bf1e274c11e4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "da01ae02a0964f7294923f7319109bf36af5a2fed58a9e121215765206cc2f86"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "da01ae02a0964f7294923f7319109bf36af5a2fed58a9e121215765206cc2f86"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "da01ae02a0964f7294923f7319109bf36af5a2fed58a9e121215765206cc2f86"
    sha256 cellar: :any,                 arm64_linux:       "380cdfec278bd1e738c445e686e9791eebed5a142dda49a649d4201f7dfdbe8f"
    sha256 cellar: :any,                 x86_64_linux:      "e238db6be96fb3fc5a9afc7480d8e14b950bd140ee48563ef5c1af59bbdf704e"
  end

  depends_on "go" => :build

  # `test do` block publishes a message to ntfy.sh
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    tags = %w[noserver]
    if OS.linux?
      tags = %w[sqlite_omit_load_extension osusergo netgo]
      ENV["CGO_ENABLED"] = "1"
      # Workaround to avoid patchelf corruption when cgo is required
      if Hardware::CPU.arm64?
        ENV["GO_EXTLINK_ENABLED"] = "1"
        ENV.append "GOFLAGS", "-buildmode=pie"
      end
    end

    system "make", "cli-deps-static-sites"
    ldflags = "-X main.version=#{version} -X main.date=#{time.iso8601} -X main.commit=#{tap.user}"
    system "go", "build", *std_go_args(ldflags:, tags:)
  end

  test do
    require "securerandom"
    random_topic = SecureRandom.hex(6)

    ntfy_in = shell_output("#{bin}/ntfy publish #{random_topic} 'Test message from HomeBrew during build'")
    ohai ntfy_in
    sleep 5
    ntfy_out = shell_output("#{bin}/ntfy subscribe --poll #{random_topic}")
    ohai ntfy_out
    assert_match ntfy_in, ntfy_out
  end
end
