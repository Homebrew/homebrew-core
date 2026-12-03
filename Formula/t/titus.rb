class Titus < Formula
  desc "High-performance secrets scanner"
  homepage "https://github.com/praetorian-inc/titus"
  url "https://github.com/praetorian-inc/titus/archive/refs/tags/v1.3.1.tar.gz"
  sha256 "67aecf377180bcd3e60969e2e4f860950e67d62f7af148e3c18719b6f285d52f"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "0b567ee6c656c382de0df669a9c86767dd93b76ed0fc732769e8e86654f9b72f"
    sha256 cellar: :any, arm64_golden_gate: "30740f73010c339d9949aa9b1465d3b966b8567ef42867ca7e458529510d5610"
    sha256 cellar: :any, arm64_tahoe:       "b00b8ed9b5e52651f975e8ef20d6b9943a117c862717a52c6ebcb843a6a6bf43"
    sha256 cellar: :any, arm64_sequoia:     "d77d7b1d79222128400f761ab5cc6c24e8a70d0e74ad71a6e1a205e3644883a7"
    sha256 cellar: :any, arm64_linux:       "613899ac1a654c6601e85a027ba7ad0696b5ce99598005a26760da88224763e8"
    sha256 cellar: :any, x86_64_linux:      "f671c8aa2ac06201d645ab86b8b348103f515717ff69211598239148ad83d71a"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "vectorscan"

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1"
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}", tags: "vectorscan"), "./cmd/titus"
    generate_completions_from_executable(bin/"titus", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/titus version")

    output = shell_output("#{bin}/titus scan https://github.com/homebrew/.github 2>stderr")
    assert_match "0 new matches\n\nNo findings.", output
    assert_match %r{[1-9]\d*/[1-9]\d* rules compiled for Hyperscan}, File.read("stderr")

    require "utils/linkage"
    libhs = formula_opt_lib("vectorscan")/shared_library("libhs")
    assert Utils.binary_linked_to_library?(bin/"titus", libhs), "No linkage with vectorscan!"
  end
end
