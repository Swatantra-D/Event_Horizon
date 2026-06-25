#!/usr/bin/env python3
"""
Script to copy and move excluded subjects from one folder to another.

Usage:
    python move_excluded_subjects.py --source <source_dir> --dest <dest_dir> [--list <excluded_list_file>]
    
    Example:
    python move_excluded_subjects.py --source "C:\\Datasets\\Main\\raw_data" --dest "C:\\Datasets\\Main\\excluded_subjects"
"""

import os
import sys
import argparse
import shutil
import pandas as pd
from pathlib import Path
from typing import List, Tuple
from datetime import datetime


class Colors:
    """ANSI color codes for terminal output"""
    GREEN = '\033[92m'
    RED = '\033[91m'
    YELLOW = '\033[93m'
    BLUE = '\033[94m'
    END = '\033[0m'

    @staticmethod
    def disable():
        """Disable colors (for non-ANSI terminals like Windows CMD)"""
        Colors.GREEN = ''
        Colors.RED = ''
        Colors.YELLOW = ''
        Colors.BLUE = ''
        Colors.END = ''


def load_excluded_subjects(excluded_list_file: str) -> List[str]:
    """
    Load excluded subjects from CSV file.
    
    Args:
        excluded_list_file: Path to the excluded subjects CSV file
        
    Returns:
        List of excluded subject IDs
        
    Raises:
        FileNotFoundError: If the file doesn't exist
        Exception: If there's an error reading the file
    """
    if not os.path.exists(excluded_list_file):
        raise FileNotFoundError(f"Excluded list file not found: {excluded_list_file}")
    
    try:
        # Try reading as CSV
        df = pd.read_csv(excluded_list_file)
        # Get the first column (assuming it contains subject IDs)
        subjects = df.iloc[:, 0].astype(str).tolist()
        # Clean up subjects (remove quotes, strip whitespace)
        subjects = [s.strip().strip('"\'') for s in subjects if s.strip()]
        return subjects
    except Exception as e:
        raise Exception(f"Error reading excluded subjects file: {e}")


def move_excluded_subjects(source_dir: str, dest_dir: str, excluded_list_file: str,
                          dry_run: bool = False, verbose: bool = True) -> Tuple[int, int, int]:
    """
    Move all excluded subjects from source to destination directory.
    
    Args:
        source_dir: Source directory containing subject folders
        dest_dir: Destination directory where subjects will be moved
        excluded_list_file: Path to excluded subjects CSV file
        dry_run: If True, only show what would be done without actually moving
        verbose: If True, print progress messages
        
    Returns:
        Tuple of (moved_count, skipped_count, error_count)
    """
    
    # Verify directories
    source_dir = Path(source_dir).resolve()
    dest_dir = Path(dest_dir).resolve()
    
    if not source_dir.exists():
        raise FileNotFoundError(f"Source directory does not exist: {source_dir}")
    
    # Create destination directory if it doesn't exist
    if not dest_dir.exists():
        if verbose:
            print(f"{Colors.YELLOW}Creating destination directory: {dest_dir}{Colors.END}")
        dest_dir.mkdir(parents=True, exist_ok=True)
    
    # Load excluded subjects
    if verbose:
        print(f"{Colors.BLUE}Loading excluded subjects from: {excluded_list_file}{Colors.END}")
    
    try:
        excluded_subjects = load_excluded_subjects(excluded_list_file)
    except Exception as e:
        print(f"{Colors.RED}Error: {e}{Colors.END}")
        return 0, 0, 1
    
    if verbose:
        print(f"{Colors.BLUE}Found {len(excluded_subjects)} excluded subjects{Colors.END}\n")
    
    # Initialize counters
    moved_count = 0
    skipped_count = 0
    error_count = 0
    
    # Process each subject
    for subject in excluded_subjects:
        source_path = source_dir / subject
        dest_path = dest_dir / subject
        
        if source_path.exists():
            try:
                if dry_run:
                    if verbose:
                        print(f"{Colors.YELLOW}[DRY RUN] Would move: {subject}{Colors.END}")
                    moved_count += 1
                else:
                    # Copy the item
                    if source_path.is_dir():
                        shutil.copytree(source_path, dest_path, dirs_exist_ok=True)
                    else:
                        shutil.copy2(source_path, dest_path)
                    
                    # Remove the source (move operation)
                    if source_path.is_dir():
                        shutil.rmtree(source_path)
                    else:
                        source_path.unlink()
                    
                    if verbose:
                        print(f"{Colors.GREEN}✓ Moved: {subject}{Colors.END}")
                    moved_count += 1
                    
            except Exception as e:
                print(f"{Colors.RED}✗ Error moving {subject}: {e}{Colors.END}")
                error_count += 1
        else:
            if verbose:
                print(f"{Colors.YELLOW}⊘ Skipped (not found): {subject}{Colors.END}")
            skipped_count += 1
    
    return moved_count, skipped_count, error_count


def main():
    """Main entry point"""
    parser = argparse.ArgumentParser(
        description='Move excluded subjects from source to destination directory',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog='''
Examples:
  python move_excluded_subjects.py --source "C:\\Datasets\\raw" --dest "C:\\Datasets\\excluded"
  python move_excluded_subjects.py -s "C:\\Datasets\\raw" -d "C:\\Datasets\\excluded" --dry-run
  python move_excluded_subjects.py -s "C:\\Datasets\\raw" -d "C:\\Datasets\\excluded" -l "C:\\custom\\list.csv"
        '''
    )
    
    parser.add_argument(
        '--source', '-s',
        required=True,
        help='Source directory containing subject folders'
    )
    
    parser.add_argument(
        '--dest', '-d',
        required=True,
        help='Destination directory where subjects will be moved'
    )
    
    parser.add_argument(
        '--list', '-l',
        default=r'C:\Datasets\Main\time_series_data\excluded_subjects.csv',
        help='Path to excluded subjects CSV file (default: C:\\Datasets\\Main\\time_series_data\\excluded_subjects.csv)'
    )
    
    parser.add_argument(
        '--dry-run',
        action='store_true',
        help='Show what would be done without actually moving files'
    )
    
    parser.add_argument(
        '--quiet', '-q',
        action='store_true',
        help='Suppress progress messages'
    )
    
    parser.add_argument(
        '--no-color',
        action='store_true',
        help='Disable colored output'
    )
    
    args = parser.parse_args()
    
    # Disable colors if requested or on Windows CMD
    if args.no_color or (sys.platform == 'win32' and 'PYCHARM_HOSTED' not in os.environ):
        Colors.disable()
    
    # Print header
    if not args.quiet:
        print(f"{Colors.BLUE}{'='*60}{Colors.END}")
        print(f"{Colors.BLUE}Move Excluded Subjects{Colors.END}")
        if args.dry_run:
            print(f"{Colors.YELLOW}[DRY RUN MODE]{Colors.END}")
        print(f"{Colors.BLUE}{'='*60}{Colors.END}\n")
    
    try:
        # Move subjects
        moved, skipped, errors = move_excluded_subjects(
            source_dir=args.source,
            dest_dir=args.dest,
            excluded_list_file=args.list,
            dry_run=args.dry_run,
            verbose=not args.quiet
        )
        
        # Print summary
        if not args.quiet:
            print(f"\n{Colors.BLUE}{'='*60}{Colors.END}")
            print(f"{Colors.BLUE}Summary:{Colors.END}")
            print(f"{Colors.GREEN}Moved: {moved}{Colors.END}")
            print(f"{Colors.YELLOW}Skipped: {skipped}{Colors.END}")
            print(f"{Colors.RED}Errors: {errors}{Colors.END}")
            print(f"{Colors.BLUE}{'='*60}{Colors.END}")
        
        # Exit with appropriate code
        if errors == 0:
            if not args.quiet:
                print(f"{Colors.GREEN}✓ Operation completed successfully!{Colors.END}")
            return 0
        else:
            if not args.quiet:
                print(f"{Colors.RED}✗ Operation completed with errors!{Colors.END}")
            return 1
            
    except Exception as e:
        print(f"{Colors.RED}Error: {e}{Colors.END}")
        return 1


if __name__ == '__main__':
    sys.exit(main())
