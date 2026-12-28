class Dtop < Formula
  desc "Terminal dashboard for Docker monitoring across multiple hosts"
  homepage "https://dtop.dev/"
  url "https://github.com/amir20/dtop/archive/refs/tags/v0.11.5.tar.gz"
  sha256 "470d78be16f1573f35b843a818084f73aecf96b95d15d4e0abf0187eb844059b"
  license "MIT"
  head "https://github.com/amir20/dtop.git", branch: "main"

  bottle do
    manifest_sha256 "9e519533240176c7b0392a1e363d57dc981cf8b49345418109e48e3c0f536930"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "888f3f65dce2e006e0c042fa0f383c7101ece87a57d5f9d39bf608789f1ea7bd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e01a60eea8cb29d614c6148c07a20880b9d9762755dbb691d723f3c94f5f742f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b5fafe65b5c583dd943aff27739794cdb4b84b297e700b62920b884541d022cf"
    sha256 cellar: :any,                 arm64_linux:       "3cd03803776054b09749fe172abbe4fe74c9a4a08426372430d419af3e0613e6"
    sha256 cellar: :any,                 x86_64_linux:      "bc176ecc0889bc09bc877fb04338c86b28586fbd95cc660ab355078bf9e7953b"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    ENV["DOCKER_HOST"] = "unix://#{testpath}/invalid.sock"

    assert_match version.to_s, shell_output("#{bin}/dtop --version")

    output = shell_output("#{bin}/dtop 2>&1", 1)
    assert_match "Socket not found: #{testpath}/invalid.sock", output
  end
end
