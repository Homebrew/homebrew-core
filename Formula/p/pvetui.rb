class Pvetui < Formula
  desc "Terminal UI for Proxmox VE"
  homepage "https://pvetui.org"
  url "https://github.com/devnullvoid/pvetui/releases/download/v1.4.7/pvetui_1.4.7_source.tar.gz"
  sha256 "97328b453f1d33aa3ee052373743028f5c263e32293560b1fbd4bea5e71fdb63"
  license "MIT"
  head "https://github.com/devnullvoid/pvetui.git", branch: "master"

  bottle do
    manifest_sha256 "ce586c507fde9c4ff11869227edcf06bed8c6d98e79c4a97531e33c8fc2f1cf7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "876cee0844bfa460591fb7ea24281f4038ed66e7177f972e81512911c2b4c3e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "876cee0844bfa460591fb7ea24281f4038ed66e7177f972e81512911c2b4c3e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "876cee0844bfa460591fb7ea24281f4038ed66e7177f972e81512911c2b4c3e0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b8e5d5f27d7ad5f59c376f304768be6ef03599b0abc22670e6bef81f8a630673"
    sha256 cellar: :any,                 x86_64_linux:      "488cd78f5c5fb5bc0a351ac20e3e60ebd463c231b11c06accc52ead0a5d63c2c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/devnullvoid/pvetui/internal/version.version=#{version}
      -X github.com/devnullvoid/pvetui/internal/version.commit=#{tap.user}
      -X github.com/devnullvoid/pvetui/internal/version.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/pvetui"
    generate_completions_from_executable(bin/"pvetui", shell_parameter_format: :cobra)
  end

  test do
    assert_match "It looks like this is your first time running pvetui.", pipe_output(bin/"pvetui", "n")
    assert_match version.to_s, shell_output("#{bin}/pvetui --version")
  end
end
