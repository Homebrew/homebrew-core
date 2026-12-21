class Gittuf < Formula
  desc "Security layer for Git repositories"
  homepage "https://gittuf.dev/"
  url "https://github.com/gittuf/gittuf/releases/download/v0.19.0/gittuf.src.tar.gz"
  sha256 "2439f41af227ad9ecde04cc8c4dd9cb3eb1c910b5af83a226379b19792aceaa3"
  license "Apache-2.0"
  head "https://github.com/gittuf/gittuf.git", branch: "main"

  bottle do
    manifest_sha256 "948e414f8f7bb115faf6d57c7214d016599cdd0957df7b6cf6e4d8fd655d988e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "72d1843ee7718b53c605efd681a21b8042d2560cb91967ff96f786f587d57685"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "72d1843ee7718b53c605efd681a21b8042d2560cb91967ff96f786f587d57685"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "72d1843ee7718b53c605efd681a21b8042d2560cb91967ff96f786f587d57685"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c165ba5413290737c23c28d7a543f63bbc85a4e0e4b334ad843053bb483da70a"
    sha256 cellar: :any,                 x86_64_linux:      "4b3fc151c7694c2ad0b7c199edbc3fc6af8c47ad0d7bc7df4cc376f1c3e819a1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/gittuf/gittuf/internal/version.gitVersion=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"gittuf", shell_parameter_format: :cobra)
  end

  test do
    system "git", "init"

    output = shell_output("#{bin}/gittuf policy init 2>&1", 1)
    assert_match(
      /Error: (required flag "signing-key" not set|signing key not specified in Git configuration)/,
      output,
    )

    output = shell_output("#{bin}/gittuf sync 2>&1", 1)
    assert_match "Error:", output
    assert_match(/(unable to identify git directory for repository|No such remote 'origin')/, output)

    assert_match version.to_s, shell_output("#{bin}/gittuf version")
  end
end
