"""
 ******************************************************************************
 * @file        : session_manager.py
 * @brief       : Implementation of the session manager for the project.
 * @author      : Tom Tamisier <tom.tamisier@edu.hefr.ch>
 * @date        : 4. July 2025
 ******************************************************************************
 * @copyright   : Copyright (c) 2022 HEIA-FR / ISC
 *                Haute école d'ingénierie et d'architecture de Fribourg
 *                Informatique et Systèmes de Communication
 * @attention   : SPDX-License-Identifier: MIT OR Apache-2.0
 ******************************************************************************
 * @details     : This file has been written by the student with the help of 
 *                ChatGPT for debugging and good practices recommendations.
"""

import os
import json
import logging
from datetime import datetime
from log_manager import logger

class SessionManager:
    def __init__(self):
        self.timestamp = datetime.today().strftime('%m-%d-%H-%M-%S')
        self.session_dir = f"sessions/{self.timestamp}"
        self.logs_dir = f"{self.session_dir}"
        self.poses_dir = f"{self.session_dir}/poses"
        self.points_dir = f"{self.session_dir}/points"
        self.points_raw_dir = f"{self.session_dir}/points/raw"
        self.points_optimized_dir = f"{self.session_dir}/points/optimized"
        self.point_labels_dir = f"{self.session_dir}/point_labels"
        
        # Create the directory structure
        self._create_directory_structure()
        
        # Update the logger to use the new log file
        self._setup_logger()
    
    def _create_directory_structure(self):
        """Create the directory structure for the session"""
        directories = [
            self.session_dir,
            self.logs_dir,
            self.poses_dir,
            self.points_dir,
            self.points_raw_dir,
            self.points_optimized_dir,
            self.point_labels_dir
        ]
        
        for directory in directories:
            os.makedirs(directory, exist_ok=True)
            logger.debug(f"Créé le dossier: {directory}")
    
    def _setup_logger(self):
        """Configure the logger to use the session log file"""
        # Update the log file to use the session directory
        from log_manager import log_manager
        
        # Create a new handler for the session log file
        log_filepath = os.path.join(self.logs_dir, f"{self.timestamp}_process.log")
        
        # Remove the old handler if it exists
        for handler in log_manager.logger.handlers[:]:
            if isinstance(handler, logging.FileHandler):
                log_manager.logger.removeHandler(handler)
        
        # Create the new handler for the session log file
        file_handler = logging.FileHandler(log_filepath, mode='w', encoding='utf-8')  # 'w' to overwrite
        file_handler.setLevel(logging.DEBUG)  # Use the DEBUG level as configured
        
        # Create formatter and add it to the handler
        formatter = logging.Formatter(
            "{asctime} - {levelname} - {name} - {message}", 
            style="{", 
            datefmt="%Y-%m-%d %H:%M:%S"
        )
        file_handler.setFormatter(formatter)
        
        # Add the handler to the logger
        log_manager.logger.addHandler(file_handler)
    
    def get_session_info(self):
        """Return the session information"""
        return {
            'timestamp': self.timestamp,
            'session_dir': self.session_dir,
            'logs_dir': self.logs_dir,
            'poses_dir': self.poses_dir,
            'points_dir': self.points_dir,
            'points_raw_dir': self.points_raw_dir,
            'points_optimized_dir': self.points_optimized_dir,
            'point_labels_dir': self.point_labels_dir
        }
    
    def export_poses(self, poses, filename=None, index=None):
        """Export the poses to the session poses directory"""
        if filename is None:
            filename = f"{index:03d}-poses_{self.timestamp}.ply"
        
        filepath = os.path.join(self.poses_dir, filename)
        
        # Import here to avoid circular imports
        from utils_3d import export_poses_to_ply_with_filename
        export_poses_to_ply_with_filename(poses, filepath)
        
        logger.info(f"Poses exportées: {filepath}")
        return filepath
    
    def export_points(self, points, filename=None, index=None):
        """Export the 3D points to the session raw and optimized directories"""
        # Import here to avoid circular imports
        from utils_3d import export_pcd_to_ply_separate
        
        # Export with the new separated directories
        export_pcd_to_ply_separate(points, self.points_raw_dir, self.points_optimized_dir, self.timestamp, index)
        
        logger.info(f"Points exportés pour l'itération {index}")
        return True
    
    def export_point_labels(self, mapp, filename=None, index=None):
        """Export the point labels to the session point_labels file"""
        if filename is None:
            filename = f"{index}-point_labels_{self.timestamp}.json"
        
        filepath = os.path.join(self.point_labels_dir, filename)
        
        points_data = []
        for point in mapp.points:
            coord_3d = point.get_coord3D_optimized()
            if coord_3d is not None:
                x, y, z = coord_3d
                point_data = {
                    'id': point.id,
                    'coordinates': {
                        'x': float(x),
                        'y': float(y),
                        'z': float(z)
                    },
                    'labels': point.get_majority_label(),
                    'track_length': point.track_length,
                    'observations_count': len(point.observations)
                }
                points_data.append(point_data)
        
        export_data = {
            'session_info': {
                'timestamp': self.timestamp,
                'session_dir': self.session_dir
            },
            'points': points_data,
            'summary': {
                'total_points': len(points_data),
                'export_timestamp': datetime.now().strftime('%Y-%m-%d %H:%M:%S')
            }
        }
        
        with open(filepath, "w") as f:
            json.dump(export_data, f, indent=2)
        
        logger.info(f"Labels des points exportés: {filepath}")
        return filepath
    
    def export_session_summary(self, mapp, execution_time=None):
        """Export the session summary"""
        summary = {
            'session_info': {
                'timestamp': self.timestamp,
                'session_dir': self.session_dir,
                'creation_time': datetime.now().strftime('%Y-%m-%d %H:%M:%S')
            },
            'statistics': {
                'total_frames': len(mapp.frames),
                'total_points': len(mapp.points),
                'tracked_points': len([p for p in mapp.points if p.track_length > 1]),
                'long_tracked_points': len([p for p in mapp.points if p.track_length > 3])
            }
        }
        
        if execution_time is not None:
            summary['execution_time_seconds'] = execution_time
        
        if mapp.points:
            tracked_points = [p for p in mapp.points if p.track_length > 1]
            if tracked_points:
                avg_track_length = sum(p.track_length for p in tracked_points) / len(tracked_points)
                summary['statistics']['average_track_length'] = avg_track_length
        
        filepath = os.path.join(self.session_dir, f"session_summary_{self.timestamp}.json")
        
        with open(filepath, "w") as f:
            json.dump(summary, f, indent=2)
        
        logger.info(f"Session summary exported: {filepath}")
        return filepath 