module aoc26;
import std::io;

import day1;

fn int main(String[] args)
{
	if (catch err = day1::day1() ) {
		io::printfn("day1 failed! %s", err);
	}

	return 0;
}
