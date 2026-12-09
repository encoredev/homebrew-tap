class Encore < Formula
  desc "Encore v2 CLI for building backend applications"
  homepage "https://encore.dev"
  license "MPL-2.0"

  # Keep the bundled libraries' @rpath IDs.  Everything in the archive loads
  # them by relative paths, and some (ICU's) have no header room for the
  # absolute IDs Homebrew would write instead.
  preserve_rpath

  release_version = "2.0.3"
  checksums = {
    "aarch64-apple-darwin" => "5dca7c4fa2e754ef8d3d65679f79dbc0ce02c2f23b33f7459f7d989a8d00e098",
    "x86_64-apple-darwin" => "5b79b45963d7fc76ed21dbaa27dab40a4de4fc7b7f3f767e14ce530ef1dbc0bb",
    "aarch64-unknown-linux-gnu" => "b5cce6694d695c31a98b7aa68642927986c14129cbd05e6720ff7932b032a993",
    "x86_64-unknown-linux-gnu" => "db832ed89c4a39426a3e6896f815e8f2e0160826c9eb0d32e87352da2519061d",
  }

  arch = "aarch64"
  platform = "apple-darwin"
  on_intel do
    arch = "x86_64"
  end
  on_linux do
    platform = "unknown-linux-gnu"
  end
  target = "#{arch}-#{platform}"

  url "https://d2f391esomvqpi.cloudfront.net/v2/v#{release_version}/encore-#{target}.tar.gz"
  version release_version
  sha256 checksums.fetch(target)

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/encore" => "encore"
    executable = bin/"encore"
    if quiet_system executable, "completion", "bash"
      generate_completions_from_executable(executable, "completion")
    end

    # `git push` to an encore:// remote runs git-remote-encore, which git
    # finds on PATH by that exact name, so only one formula can link it.
    # Another Encore formula's (v1's, or another channel's) pushes the same
    # way, so it is left in place; this formula's own, from the version being
    # upgraded, is replaced.
    linked = HOMEBREW_PREFIX/"bin/git-remote-encore"
    other_formula = linked.exist? && !linked.realpath.to_s.start_with?("#{HOMEBREW_CELLAR}/#{name}/")
    bin.install_symlink libexec/"bin/git-remote-encore" unless other_formula
  end

  def caveats
    <<~EOS
      Encore downloads its optional parts, such as the Postgres local databases
      run on and each language's runtime, when an app first needs them, and
      keeps them apart from this formula. To fetch what an app needs now, run
      in the app:
        encore component add
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/encore --version")
  end
end
