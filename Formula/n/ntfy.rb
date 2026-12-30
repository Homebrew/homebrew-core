class Ntfy < Formula
  desc "Send push notifications to your phone or desktop via PUT/POST"
  homepage "https://ntfy.sh/"
  url "https://github.com/binwiederhier/ntfy/archive/refs/tags/v2.41.0.tar.gz"
  sha256 "103d4ed7ae25581b334cc80ea78aa9ec743a1f3cfa7ac25b2a893e9ff7c3a64c"
  license any_of: ["Apache-2.0", "GPL-2.0-only"]
  head "https://github.com/binwiederhier/ntfy.git", branch: "main"

  bottle do
    manifest_sha256 "a64b63998782f3aab55d1b9ca8a470da18625e3c68027dbc03b1c731eef531af"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "05397340940021b72453482ae34b40f5dd6953e0e66b1fc16281b1d52ea3901b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "05397340940021b72453482ae34b40f5dd6953e0e66b1fc16281b1d52ea3901b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "05397340940021b72453482ae34b40f5dd6953e0e66b1fc16281b1d52ea3901b"
    sha256 cellar: :any,                 arm64_linux:       "695ff054ee5c34a604942d5cd5473db8eb2795e6f58824ba964d06288146ddbc"
    sha256 cellar: :any,                 x86_64_linux:      "446cc10861986cb79162ab013a4c1ddc77de4ffed7a4d280163756253692c157"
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
