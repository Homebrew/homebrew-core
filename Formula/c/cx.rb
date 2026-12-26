class Cx < Formula
  desc "CLI for querying and managing Coralogix observability data"
  homepage "https://github.com/coralogix/cx-cli"
  url "https://github.com/coralogix/cx-cli/archive/refs/tags/v0.1.42.tar.gz"
  sha256 "1a514c7929c916ab230b4187fc2d741066d17d8c604f28dc18f089be51b566f7"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "205ef281c5cc87b0c1c12420d0d0abd6c9bc3b9f22b384475f83b54f81416544"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2c366407024a80088263d29ffe6aeb0bdf564f53d36716436b6d591aeb565f4c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b996ced7384474cf33a8094f19b785db0a40a831bdf7bc586126f80e445ecc6a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "40f2325abd569c30ae0016025ee17bba26ade04b55b7462678801d34973fae98"
    sha256 cellar: :any,                 arm64_linux:       "5e23397fbf54a04bc926dfccfcd53a2f485946086c26336dd208b5079e4d3ffc"
    sha256 cellar: :any,                 x86_64_linux:      "b78ea520f240b45934dc94325a71eb6024e71bcac29c91a36bf566a8937f102f"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "dbus"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    ENV["CX_NO_UPDATE_NOTIFIER"] = "1"
    assert_match version.to_s, shell_output("#{bin}/cx --version")

    schema = JSON.parse(shell_output("#{bin}/cx schema"))
    assert_equal "cx", schema["name"]
  end
end
