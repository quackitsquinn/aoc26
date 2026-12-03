module aoc26;
import std::io;

import day1;
import day2;
import day3;

fn int main(String[] args)
{
	if (catch err = day1::day1() ) {
		io::printfn("day1 failed! %s", err);
	}

	if (catch err = day2::day2() ) {
		io::printfn("day2 failed! %s", err);
	}

	if (catch err = day3::day3() ) {
		io::printfn("day3 failed! %s", err);
	}

	return 0;
}
