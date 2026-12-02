class DjangoCompletion < Formula
  desc "Bash completion for Django"
  homepage "https://www.djangoproject.com/"
  url "https://github.com/django/django/archive/refs/tags/6.1.4.tar.gz"
  sha256 "6c855bd60b9a28d7d30110ec60331f17e8630a697fe2392a824b7a28f7976c5c"
  license "BSD-3-Clause"
  head "https://github.com/django/django.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "22ee7b6e483d9fe883faa74414dddeeb7976502716a6fa4dbdaab842fb5fc12c"
    sha256 cellar: :any_skip_relocation, all: "950ae5ef80f0a4143d8926cd9b6b8a911d33d0ae4fbea4715953f7c5deaeb2ea"
  end

  deny_network_access!

  def install
    bash_completion.install "extras/django_bash_completion" => "django"
  end

  test do
    assert_match "-F _django_completion",
      shell_output("bash -c 'source #{bash_completion}/django && complete -p django-admin'")
  end
end
