#!/bin/bash

find homework6/data -type f | grep -E '(genome|GCA)[^/]*$'
