class Fluxcd < Formula
  desc "Open and extensible continuous delivery solution for Kubernetes"
  homepage "https://fluxcd.io"
  url "https://github.com/fluxcd/flux2/archive/refs/tags/v2.10.2.tar.gz"
  sha256 "8c849ca21236e588f848e0b6d57006723f831ce0773fc66246dd9f2694ecc27a"
  license "Apache-2.0"
  head "https://github.com/fluxcd/flux2.git", branch: "main"

  bottle do
    manifest_sha256 "56d261da779fe1e1e80ae11c514bc9fa8b4c1418054038d8b020243280a9cc1a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e40ff3c591f8a1a114b801fd81548d7e3654649ae107a74b655d122bc39b5397"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d44811237f4807526d8811a2ffbbdd8fc5d47feca82f6a73e68e2942320a57fd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7afc7fbb2cdf4bd32bdfe8788dfe42383facb98c7cb64d347ef5859384f51949"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f30bb04ce216982cf0a293d0c092b8a432938d1e1ae97ce5209160d45eb9b7ac"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ed89de6ac720daa64392c565f0201546078ad7849a9386d831ee88228671cc9c"
  end

  depends_on "go" => :build
  depends_on "kustomize" => :build

  conflicts_with "fantom", because: "both install `flux` binaries"
  conflicts_with "flux", because: "both install `flux` binaries"

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
    system "make", "cmd/flux/.manifests.done"
  end

  def install
    system "make", "build", "VERSION=#{version}"
    bin.install "bin/flux"
    generate_completions_from_executable(bin/"flux", "completion")
  end

  test do
    assert_match "connection refused",
      shell_output("#{bin}/flux reconcile source git test 2>&1", 1)
  end
end
